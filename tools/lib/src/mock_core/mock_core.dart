import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_tools/src/mock_core/shadow_boiler.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

/// The recorded responses of one backend ref
/// (`packages/gi_core_api/test/fixtures/core/<ref>/<endpointId>/<case>.*`).
final class MockCoreFixtures {
  const new(this.ref, this.json, this.text);

  /// Loads every `<endpointId>/<case>.json` (and the companion text files,
  /// e.g. `ok.set-cookie.txt`) under [dir].
  factory load(Directory dir) {
    if (!dir.existsSync()) {
      throw ArgumentError.value(dir.path, 'dir', 'no such fixtures folder');
    }
    final json = <String, Map<String, Object?>>{};
    final text = <String, Map<String, String>>{};
    final folders = dir.listSync().whereType<Directory>().toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    for (final folder in folders) {
      final id = folder.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
      final files = folder.listSync().whereType<File>().toList()
        ..sort((a, b) => a.path.compareTo(b.path));
      for (final file in files) {
        final name = file.uri.pathSegments.last;
        if (name.endsWith('.json')) {
          (json[id] ??= {})[name.substring(0, name.length - 5)] = jsonDecode(
            file.readAsStringSync(),
          );
        } else {
          (text[id] ??= {})[name] = file.readAsStringSync().trim();
        }
      }
    }
    return MockCoreFixtures(
      dir.uri.pathSegments.lastWhere((s) => s.isNotEmpty),
      json,
      text,
    );
  }

  /// The backend ref (folder name) the fixtures were recorded against.
  final String ref;

  /// Endpoint id -> case name -> decoded JSON body.
  final Map<String, Map<String, Object?>> json;

  /// Endpoint id -> file name -> text (non-JSON companions).
  final Map<String, Map<String, String>> text;

  static const _preferredCases = ['ok', 'seeded', 'owner', 'initialized'];

  /// The success case served for [endpointId]: the first of `ok`, `seeded`,
  /// `owner`, `initialized`, else the first case not named `error_*`.
  Object? success(String endpointId) {
    final cases = json[endpointId];
    if (cases == null) return null;
    for (final name in _preferredCases) {
      if (cases.containsKey(name)) return _copy(cases[name]);
    }
    for (final MapEntry(:key, :value) in cases.entries) {
      if (!key.startsWith('error_')) return _copy(value);
    }
    return null;
  }

  /// Every success case of [endpointId].
  Iterable<Object?> successCases(String endpointId) sync* {
    for (final MapEntry(:key, :value)
        in (json[endpointId] ?? const {}).entries) {
      if (!key.startsWith('error_')) yield _copy(value);
    }
  }

  static Object? _copy(Object? json) => jsonDecode(jsonEncode(json));
}

/// The fixtures folder for [ref], or (when that folder does not exist) the
/// most recently changed one under [root]: "the latest backendRef".
Directory resolveFixturesDir(Directory root, String? ref) {
  if (ref != null) {
    final dir = Directory('${root.path}/$ref');
    if (dir.existsSync()) return dir;
  }
  final dirs = root.listSync().whereType<Directory>().toList()
    ..sort((a, b) => b.statSync().modified.compareTo(a.statSync().modified));
  if (dirs.isEmpty) {
    throw StateError('No fixtures under ${root.path}');
  }
  return dirs.first;
}

/// Which generation of GI Core [MockCore] behaves like.
enum MockCoreMode {
  /// An older GI Core: the refresh token travels only as a cookie,
  /// `X-GI-Client` is ignored and there are no homes.
  legacy,

  /// A GI Core with homes and mobile session mode.
  current,
}

/// A home of a [MockCore] in [MockCoreMode.current]. Devices, rooms and
/// automations no home lists belong to the first home.
final class MockHome {
  const new(
    this.id,
    this.name, {
    this.deviceIds = const {},
    this.roomIds = const {},
    this.automationIds = const {},
  });

  final String id;
  final String name;
  final Set<String> deviceIds;
  final Set<String> roomIds;
  final Set<String> automationIds;
}

/// What a home role allows.
enum _HomeAction { read, control, manageDevices }

final class _Session {
  new(this.id, this.user, this.password, this.refresh, this.createdAt);

  final String id;
  final DateTime createdAt;
  final Map<String, Object?> user;
  final String password;
  String refresh;

  /// The token the last rotation replaced.
  String? previousRefresh;
  bool revoked = false;
}

final class _Access {
  const new(this.session, this.expiresAt);

  final _Session session;
  final DateTime expiresAt;
}

/// Dev-only GI Core (plan §17.1): serves the catalog endpoints
/// ([GiEndpoints.all]) from recorded fixtures with a minimal in-memory auth.
///
/// * `POST /auth/login` takes exactly `{email, password}` (anything else is
///   `VALIDATION_FAILED`, like Core); any e-mail signs in as the recorded
///   owner with that e-mail. With [password] set, only that password works
///   (`AUTH_INVALID_CREDENTIALS` otherwise). There is no rate limit.
/// * The refresh cookie (`gi_refresh_token`, `Path=/api/v1/auth/refresh`)
///   rotates on every `POST /auth/refresh`; replaying a rotated one answers
///   `AUTH_REFRESH_TOKEN_REUSED` and revokes the session, as Core does.
/// * Access tokens are opaque and live [accessTokenTtl]; then
///   `AUTH_ACCESS_TOKEN_EXPIRED`.
/// * `GET /auth/me` and `GET /users/me/profile` return the recorded owner
///   with the signed-in e-mail; `POST /users/me/change-password` checks the
///   body (and the current password when [password] is set) and revokes the
///   other sessions.
/// * `GET /devices/{id}` serves the recorded details by id; a listed device
///   without a recorded detail gets one built from the list item. With
///   [freshLastSeen], a device's non-null `lastSeenAt` is the request time,
///   so the app sees it online.
/// * The M2 writes act on an in-memory copy of the recorded details (plan
///   §12), checked in GI Core's order: `PUT .../entities/{entityId}/state`
///   (`{"state": bool}`; 404 `DEVICE_ENTITY_NOT_FOUND`, 409
///   `HEATING_SUSPENDED` for ON while suspended, 422 `ENTITY_NOT_WRITABLE`,
///   409 `ENTITY_DISABLED`, 503 `DEVICE_OFFLINE`, then [switchFailure] on a
///   legacy device). A legacy device is confirmed at once; a GI_EDGE_V1
///   device is written optimistically, or not at all in dry-run, where the
///   answer carries the OLD state. `PATCH /devices/{id}` takes
///   `heatingSuspended` and `dryRun` (suspending turns every switch OFF and
///   the effective mode to OFF); `PATCH .../control-strategy` takes all
///   three fields within Core's ranges.
/// * M3: heating schedules are stateful per device (`201`/`200`/`204`,
///   `HEATING_SCHEDULE_NOT_FOUND`, DTO validation) and reconciled into
///   `controlStrategy` on the UTC clock like Core. Sessions list the live
///   in-memory sessions (`current` marks the caller); revoke, logout-all,
///   recovery regenerate/reset and the profile update act on memory. The
///   other M3 reads (weather, sun, PV, PV plan, history) serve fixtures.
/// * Anything else is Core's `404 HTTP_404` envelope.
///
/// [mode] picks the generation of GI Core:
///
/// * [MockCoreMode.legacy]: cookie sessions only, `X-GI-Client` ignored,
///   `GET /homes` is `404 HTTP_404`, `homeId` on `GET /devices` and in the
///   `POST /rooms` body is `400 VALIDATION_FAILED`.
/// * [MockCoreMode.current] (default): with `X-GI-Client: mobile` the refresh
///   token travels in the body and no cookie is set; replaying the token the
///   last rotation replaced revokes the session
///   (`AUTH_REFRESH_TOKEN_REUSED`), an older one is
///   `AUTH_REFRESH_TOKEN_INVALID`, as the live session rotation contract
///   test records; a session ends [sessionTtl] after login.
///   `GET /homes` lists the account's [homes]; devices, rooms and automations
///   carry `homeId` and are limited to those homes, narrowed by `homeId`. The
///   instance role and the home role both apply: a device of a home the
///   account has no role in is `404 DEVICE_NOT_FOUND`, a role that lacks the
///   action is `403 HOME_FORBIDDEN` (an automation: `404`), weather, sun and
///   PV forecast need one home (`422 HOME_REQUIRED` when ambiguous,
///   `404 HOME_NOT_FOUND` for a foreign one).
///
/// Pairing (current mode): any complete code but `0000-0000` claims a
/// simulated GI Boiler. It confirms by itself [pairingConfirmAfter] after the
/// claim (never when `null`), or as `POST /__test/pairing {action}` says
/// (`confirm`, `refuse`, `expire`). Unpairing releases the device.
///
/// An account without an entry in [setMembership] owns every home.
final class MockCore {
  new({
    required this.fixtures,
    this.password,
    this.accessTokenTtl = const Duration(minutes: 15),
    this.freshLastSeen = true,
    DateTime Function()? now,
    Random? random,
    this.mode = MockCoreMode.current,
    this.homes = const [MockHome(defaultHomeId, 'Mój dom')],
    this.sessionTtl = const Duration(days: 30),
    this.setupOverrides = const {},
    this.shadowBoiler = false,
    this.pairingConfirmAfter = const Duration(seconds: 6),
  }) : _now = now ?? DateTime.now,
       _random = random ?? Random.secure();

  /// Changing it models an upgrade (or rollback) of the appliance: stored
  /// sessions stay.
  MockCoreMode mode;

  final List<MockHome> homes;

  /// How long a session lives; a rotation does not extend it.
  final Duration sessionTtl;

  /// Fields replacing the recorded `/setup/status` ones, so that two mocks
  /// can be told apart as two appliances.
  final Map<String, Object?> setupOverrides;

  /// Adds a synthetic GI Boiler in SHADOW mode ([ShadowBoiler]) to the
  /// devices of a current-mode GI Core, with `GET .../boiler/config`.
  final bool shadowBoiler;

  /// When the simulated device of a pairing confirms by itself.
  final Duration? pairingConfirmAfter;

  /// Pairings by id, oldest first.
  final Map<String, _Pairing> _pairings = {};

  /// List items of the devices pairing added, by id.
  final Map<String, Map<String, Object?>> _pairedDevices = {};

  /// What the device does with every open pairing: `confirm`, `refuse` or
  /// `expire`.
  void actOnPairings(String action) {
    for (final pairing in _pairings.values) {
      if (pairing.state != 'AWAITING_CONFIRM') continue;
      switch (action) {
        case 'confirm':
          pairing.state = 'COMPLETING';
        case 'refuse':
          pairing
            ..state = 'CANCELLED'
            ..failureCode = 'DEVICE_REFUSED';
        case 'expire':
          pairing
            ..state = 'FAILED'
            ..failureCode = 'EXPIRED';
        default:
          throw ArgumentError.value(action, 'action');
      }
    }
  }

  static const defaultHomeId = 'd1000000-0000-4000-8000-000000000001';
  static const secondHomeId = 'd2000000-0000-4000-8000-000000000002';

  /// E-mail -> home id -> role, for the accounts [setMembership] touched.
  final Map<String, Map<String, HomeRole>> _memberships = {};

  /// E-mail -> instance role replacing the recorded one.
  final Map<String, UserRole> _instanceRoles = {};

  /// Two homes: the second one gets the last recorded device and room.
  static List<MockHome> twoHomes(MockCoreFixtures fixtures) {
    String? lastId(Object? rows) => rows is List && rows.isNotEmpty
        ? (rows.last as Map<String, Object?>)['id'] as String?
        : null;
    final list = fixtures.success('DevicesController_list');
    final device = lastId(list is Map<String, Object?> ? list['items'] : null);
    final room = lastId(fixtures.success('RoomsController_list'));
    return [
      const MockHome(defaultHomeId, 'Mój dom'),
      MockHome(
        secondHomeId,
        'Domek letniskowy',
        deviceIds: {?device},
        roomIds: {?room},
      ),
    ];
  }

  /// Gives [email] the [role] in the home [homeId]; `null` takes the
  /// access away.
  void setMembership(String email, String homeId, HomeRole? role) {
    final roles = _memberships[email] ??= {
      for (final home in homes) home.id: HomeRole.owner,
    };
    if (role == null) {
      roles.remove(homeId);
    } else {
      roles[homeId] = role;
    }
  }

  /// The instance role of [email] from the next request on.
  void setInstanceRole(String email, UserRole role) {
    _instanceRoles[email] = role;
    for (final session in _sessions) {
      if (session.user['email'] == email) {
        session.user['role'] = role.name.toUpperCase();
      }
    }
  }

  /// Revokes the sessions of [email], or every session.
  void revokeSessions([String? email]) {
    for (final session in _sessions) {
      if (email == null || session.user['email'] == email) {
        session.revoked = true;
      }
    }
  }

  final MockCoreFixtures fixtures;

  /// The only accepted password; null accepts any non-empty one.
  String? password;
  final Duration accessTokenTtl;
  final bool freshLastSeen;
  final DateTime Function() _now;
  final Random _random;

  /// A failure the legacy switch commands answer with instead of switching:
  /// a key of [switchFailures]. Null switches normally.
  String? switchFailure;

  /// The legacy-path failures of `PUT .../state` and their HTTP status
  /// (`esphome-switch-command.service.ts`).
  static const switchFailures = <String, int>{
    'ESPHOME_DEVICE_UNREACHABLE': 503,
    'ESPHOME_COMMAND_REJECTED': 502,
    'ESPHOME_COMMAND_UNCONFIRMED': 502,
    'ESPHOME_COMMAND_TIMEOUT': 504,
  };

  /// Device details changed by the M2 writes, by device id.
  final Map<String, Map<String, Object?>> _changed = {};

  final Map<String, _Session> _sessionsByRefresh = {};
  final Map<String, _Access> _accessTokens = {};
  final List<_Session> _sessions = [];

  static const apiPrefix = '/api/v1';
  static const String cookieName = RefreshCookieCodec.defaultName;
  static const _cookiePath = '$apiPrefix/auth/refresh';

  /// Heating schedules by device id (seeded from the recorded list rows of
  /// that device), oldest first.
  final Map<String, List<Map<String, Object?>>> _schedules = {};
  int _nextScheduleId = 1;

  /// Registered push installations keyed by `appInstallId`.
  final Map<String, Map<String, Object?>> _pushInstallations = {};

  /// Synthetic notifications for `MockCoreMode.current`.
  final List<Map<String, Object?>> _notifications = [];
  final Set<String> _dismissedNotifications = {};
  final Map<String, Map<String, Object?>> _notificationPreferences = {
    for (final category in NotificationCategory.known)
      category.wireValue: {
        'category': category.wireValue,
        'inAppEnabled': true,
        'pushEnabled': true,
        'minSeverity': 'INFO',
        'quietStartMin': null,
        'quietEndMin': null,
        'utcOffsetMin': 60,
      },
  };
  final List<Map<String, Object?>> _notificationOverrides = [];

  /// Fields changed by `PATCH /users/me/profile`.
  final Map<String, Object?> _profilePatch = {};

  /// The code of the last `POST /auth/recovery/regenerate`.
  String? _recoveryCode;

  /// Sessions that are not revoked.
  int get activeSessions => _sessions.where((s) => !s.revoked).length;

  Handler get handler => _handle;

  /// Answers one request without a socket, for the transport of a test.
  Future<({int status, Map<String, List<String>> headers, String body})> answer(
    String method,
    Uri uri, {
    Map<String, String> headers = const {},
    String? body,
  }) async {
    final response = await _handle(
      Request(method, uri, headers: headers, body: body),
    );
    return (
      status: response.statusCode,
      headers: response.headersAll,
      body: await response.readAsString(),
    );
  }

  /// [handler] that also takes the hooks of integration tests, as JSON:
  /// `POST /__test/mode {mode}`, `/__test/membership {email, homeId, role}`
  /// (`role` null removes the access) and `/__test/revoke-sessions {email?}`.
  Handler get handlerWithTestHooks => (request) async {
    final segments = request.url.pathSegments;
    if (request.method != 'POST' || segments.firstOrNull != '__test') {
      return await _handle(request);
    }
    final body =
        jsonDecode(await request.readAsString()) as Map<String, Object?>;
    switch (segments.last) {
      case 'mode':
        mode = MockCoreMode.values.byName(body['mode']! as String);
      case 'membership':
        final role = body['role'] as String?;
        setMembership(
          body['email']! as String,
          body['homeId']! as String,
          role == null ? null : HomeRole.values.byName(role),
        );
      case 'pairing':
        actOnPairings(body['action']! as String);
      case 'revoke-sessions':
        revokeSessions(body['email'] as String?);
      default:
        return Response.notFound(null);
    }
    return Response(204);
  };

  Future<Response> _handle(Request request) async {
    final requestId =
        request.headers['x-request-id'] ?? _uuid(); // Core echoes it.
    Response response;
    try {
      response = await _route(request, requestId);
    } on _Reply catch (reply) {
      response = reply.response;
    }
    return response.change(headers: {'x-request-id': requestId});
  }

  Future<Response> _route(Request request, String requestId) async {
    final path = '/${request.url.path}';
    final match = _match(request.method, path);
    if (match == null) {
      return _error(
        request,
        requestId,
        404,
        'HTTP_404',
        'Cannot ${request.method} $path',
      );
    }
    final (endpoint, params) = match;
    final legacy = mode == MockCoreMode.legacy;
    if (legacy &&
        (endpoint.id == GiEndpoints.homesList.id ||
            endpoint.feature == 'pairing' ||
            endpoint.feature == 'notifications')) {
      return _error(
        request,
        requestId,
        404,
        'HTTP_404',
        'Cannot ${request.method} $path',
      );
    }

    _Access? access;
    if (endpoint.requiresAuth) {
      access = _authenticate(request, requestId);
      final role = UserRole.values.firstWhere(
        (r) => r.name.toUpperCase() == access!.session.user['role'],
        orElse: () => UserRole.user,
      );
      if (!endpoint.allows(role)) {
        return _error(request, requestId, 403, 'HTTP_403', 'Forbidden');
      }
    }
    final homeId = request.url.queryParameters['homeId'];
    if (legacy) {
      if (homeId != null && endpoint.id == GiEndpoints.devicesList.id) {
        return _error(
          request,
          requestId,
          400,
          'VALIDATION_FAILED',
          'Validation failed.',
          details: {
            'homeId': ['property homeId should not exist'],
          },
        );
      }
    } else if (access != null) {
      _checkAccess(request, requestId, endpoint, params, access, homeId);
    }

    if (endpoint.id == GiEndpoints.setupStatus.id &&
        setupOverrides.isNotEmpty) {
      return _json({
        ...?fixtures.success(endpoint.id) as Map<String, Object?>?,
        ...setupOverrides,
      });
    }

    switch (endpoint.id) {
      case 'DevicePairingController_claim':
        return await _claimPairing(request, requestId, access!.session);
      case 'DevicePairingController_status':
        return _pairing(request, requestId, access!.session, params);
      case 'DevicePairingController_cancel':
        return _pairing(request, requestId, access!.session, params);
      case 'DevicePairingController_unpair':
        return await _unpair(
          request,
          requestId,
          access!.session,
          params['deviceId']!,
        );
      case 'HomesController_list':
        return _json(_homesOf(access!.session));
      case 'AuthController_login':
        return await _login(request, requestId);
      case 'AuthController_refresh':
        return await _refresh(request, requestId);
      case 'AuthController_logout':
        access!.session.revoked = true;
        return Response(204, headers: {'set-cookie': _clearCookie()});
      case 'AuthController_getMe':
        return _json({
          ...?fixtures.success(endpoint.id) as Map<String, Object?>?,
          ..._identity({...access!.session.user, ..._profilePatch}),
        });
      case 'UsersController_getProfile':
        return _json(_profile(access!.session));
      case 'UsersController_updateProfile':
        return await _updateProfile(request, requestId, access!.session);
      case 'AuthController_listSessions':
        return _json([
          for (final s in _sessions.reversed)
            if (!s.revoked)
              _sessionInfo(s, current: identical(s, access!.session)),
        ]);
      case 'AuthController_revokeSession':
        return _revokeSession(
          request,
          requestId,
          access!.session,
          params['sessionId']!,
        );
      case 'AuthController_logoutAll':
        for (final s in _sessions) {
          s.revoked = true;
        }
        return Response(204, headers: {'set-cookie': _clearCookie()});
      case 'AuthController_regenerateRecoveryCode':
        _recoveryCode = [
          for (var g = 0; g < RecoveryCodeFormat.groups; g++)
            _hex(2).toUpperCase(),
        ].join('-');
        return _json({'recoveryCode': _recoveryCode});
      case 'AuthController_recoveryReset':
        return await _recoveryReset(request, requestId);
      case 'EnvironmentController_refresh':
        // The app ignores the row; no provider is ever called.
        return _json({'providerStatus': 'ok'}, status: 201);
      case 'HeatingScheduleController_list':
        await _mutableDevice(request, requestId, params['id']!);
        return _json(_schedulesOf(params['id']!));
      case 'HeatingScheduleController_create':
        return await _createSchedule(request, requestId, params['id']!);
      case 'HeatingScheduleController_update':
        return await _updateSchedule(
          request,
          requestId,
          params['id']!,
          params['scheduleId']!,
        );
      case 'HeatingScheduleController_remove':
        return await _removeSchedule(
          request,
          requestId,
          params['id']!,
          params['scheduleId']!,
        );
      case 'UsersController_changePassword':
        return await _changePassword(request, requestId, access!.session);
      case 'DevicesController_get':
        return _device(request, requestId, params['id']!);
      case 'DeviceEspHomeSyncController_setSwitchState':
        return await _setSwitchState(
          request,
          requestId,
          params['id']!,
          params['entityId']!,
        );
      case 'DevicesController_update':
        return await _updateDevice(request, requestId, params['id']!);
      case 'BoilerConfigController_get' when !legacy:
        return _boilerConfig(request, requestId, params['id']!);
      case 'DeviceEventsController_list' when !legacy:
        return _deviceEvents(request, requestId, params['id']!);
      case 'HomesController_rename':
        return await _renameHome(request, requestId, access!.session, params);
      case 'HomesController_moveDevice':
        return await _moveDevice(request, requestId, access!.session, params);
      case 'HomesController_members':
        return _members(request, requestId, access!.session, params);
      case 'HomesController_accept':
        return await _acceptInvitation(request, requestId, access!.session);
      case 'HomesController_role':
        return await _changeMemberRole(
          request,
          requestId,
          access!.session,
          params,
        );
      case 'HomesController_remove':
        return _removeMember(request, requestId, access!.session, params);
      case 'DevicesController_list':
        final list = _withPaired(
          _withBoiler(_withRoomIds(fixtures.success(endpoint.id))),
        );
        return _json(
          _freshen(
            legacy ? list : _scopedDevices(list, access!.session, homeId),
          ),
        );
      case 'RoomsController_list':
        return _json(
          legacy
              ? _sortedRooms()
              : _scoped(_sortedRooms(), access!.session, homeId, _homeOfRoom),
        );
      case 'RoomsController_create':
        return await _createRoom(request, requestId, access!.session);
      case 'RoomsController_update':
        return await _updateRoom(request, requestId, params['id']!);
      case 'AutomationsController_list':
        return _json(
          legacy
              ? _automations
              : _scoped(
                  _automations,
                  access!.session,
                  homeId,
                  _homeOfAutomation,
                ),
        );
      case 'AutomationsController_setEnabled':
        return await _setAutomationEnabled(request, requestId, params['id']!);
      case 'AutomationsController_remove':
        return _deleteAutomation(request, requestId, params['id']!);
      case 'DevicesController_updateControlStrategy':
        return await _updateControlStrategy(request, requestId, params['id']!);
      case 'PushController_register':
        return await _registerPush(request, requestId);
      case 'PushController_list':
        return _json(_pushInstallations.values.toList(growable: false));
      case 'PushController_test':
        return _testPush(request, requestId, params['appInstallId']!);
      case 'PushController_remove':
        return _removePush(request, requestId, params['appInstallId']!);
      case 'NotificationsController_list':
        return _listNotifications(request);
      case 'NotificationsController_unreadCount':
        return _json(_unreadNotificationsCount(homeId));
      case 'NotificationsController_stream':
        return Response.ok(
          'event: keepalive\ndata: {}\n\n',
          headers: const {'content-type': 'text/event-stream'},
        );
      case 'NotificationsController_markRead':
        return _setNotificationRead(request, requestId, params['id']!, true);
      case 'NotificationsController_markUnread':
        return _setNotificationRead(request, requestId, params['id']!, false);
      case 'NotificationsController_dismiss':
        return _dismissNotification(request, requestId, params['id']!);
      case 'NotificationsController_markAllRead':
        return _json(_markAllNotificationsRead(homeId));
      case 'NotificationsController_getPreferences':
        return _json(_notificationPreferences.values.toList(growable: false));
      case 'NotificationsController_updatePreferences':
        return await _updateNotificationPreferences(request);
      case 'NotificationsController_getOverrides':
        return _json(_notificationOverrides);
      case 'NotificationsController_updateOverrides':
        return await _updateNotificationOverrides(request);
    }

    if (endpoint.method != HttpMethod.get) {
      return _error(
        request,
        requestId,
        501,
        'HTTP_501',
        'mock_core does not implement ${endpoint.id}',
      );
    }
    final body = fixtures.success(endpoint.id);
    if (body == null) {
      return _error(
        request,
        requestId,
        404,
        'HTTP_404',
        'mock_core has no fixture for ${endpoint.id}',
      );
    }
    return _json(_freshen(body));
  }

  /// Every catalog endpoint with its path as a pattern and the placeholder
  /// names (`/devices/{id}` -> `^/api/v1/devices/([^/]+)/?$`, `[id]`).
  static final List<(Endpoint, RegExp, List<String>)> _routes = [
    for (final endpoint in GiEndpoints.all) _compileRoute(endpoint),
  ];

  static (Endpoint, RegExp, List<String>) _compileRoute(Endpoint endpoint) {
    final names = <String>[];
    final pattern = StringBuffer('^');
    var last = 0;
    final full = '$apiPrefix${endpoint.path}';
    for (final match in RegExp(r'\{(\w+)\}').allMatches(full)) {
      pattern
        ..write(RegExp.escape(full.substring(last, match.start)))
        ..write('([^/]+)');
      names.add(match[1]!);
      last = match.end;
    }
    pattern
      ..write(RegExp.escape(full.substring(last)))
      ..write(r'/?$');
    return (endpoint, RegExp(pattern.toString()), names);
  }

  (Endpoint, Map<String, String>)? _match(String method, String path) {
    for (final (endpoint, pattern, names) in _routes) {
      if (endpoint.method.verb != method) continue;
      final match = pattern.firstMatch(path);
      if (match == null) continue;
      return (
        endpoint,
        {
          for (var i = 0; i < names.length; i++)
            names[i]: Uri.decodeComponent(match[i + 1]!),
        },
      );
    }
    return null;
  }

  // --- Pairing -------------------------------------------------------------

  Future<Response> _registerPush(Request request, String requestId) async {
    final decoded = jsonDecode(await request.readAsString());
    if (decoded is! Map<String, Object?>) {
      return _error(
        request,
        requestId,
        400,
        'VALIDATION_FAILED',
        'Validation failed.',
      );
    }
    final installId = decoded['appInstallId'] as String? ?? _uuid();
    final entry = <String, Object?>{
      'id': 'mock-push-$installId',
      'appInstallId': installId,
      'platform': decoded['platform'] ?? 'ANDROID',
      'provider': decoded['provider'] ?? 'FCM',
      'appVersion': decoded['appVersion'],
      'lastSeenAt': _now().toUtc().toIso8601String(),
      'invalidated': false,
    };
    _pushInstallations[installId] = entry;
    return _json(entry);
  }

  Response _testPush(Request request, String requestId, String installId) {
    if (!_pushInstallations.containsKey(installId)) {
      return _error(
        request,
        requestId,
        404,
        GiErrorCodes.pushInstallationNotFound,
        'Push installation not found.',
      );
    }
    return _json({
      'accepted': true,
      'providerMessageId': 'projects/gi-home-mock/messages/mock-1',
    });
  }

  Response _removePush(Request request, String requestId, String installId) {
    if (_pushInstallations.remove(installId) == null) {
      return _error(
        request,
        requestId,
        404,
        GiErrorCodes.pushInstallationNotFound,
        'Push installation not found.',
      );
    }
    return Response(204);
  }

  Response _listNotifications(Request request) {
    final query = request.url.queryParameters;
    final unreadOnly = query['unreadOnly'] == 'true';
    final includeResolved = query['includeResolved'] != 'false';
    final category = query['category'];
    final severity = query['severity'];
    final homeId = query['homeId'];
    final deviceId = query['deviceId'];
    final items = _notifications.where((item) {
      if (_dismissedNotifications.contains(item['id'])) return false;
      if (unreadOnly && item['read'] == true) return false;
      if (!includeResolved && item['resolvedAt'] != null) return false;
      if (category != null && item['category'] != category) return false;
      if (severity != null && item['severity'] != severity) return false;
      if (homeId != null && item['homeId'] != homeId) return false;
      if (deviceId != null && item['deviceId'] != deviceId) return false;
      return true;
    }).toList();
    return _json({'items': items, 'nextCursor': null});
  }

  Map<String, Object?> _unreadNotificationsCount(String? homeId) {
    final unread = _notifications.where(
      (item) =>
          !_dismissedNotifications.contains(item['id']) &&
          item['read'] != true &&
          (homeId == null || item['homeId'] == homeId),
    );
    return {
      'unread': unread.length,
      'unreadCritical': unread
          .where((item) => item['severity'] == 'CRITICAL')
          .length,
      'unresolvedUnread': unread
          .where((item) => item['resolvedAt'] == null)
          .length,
    };
  }

  Response _setNotificationRead(
    Request request,
    String requestId,
    String id,
    bool read,
  ) {
    for (final item in _notifications) {
      if (item['id'] == id && !_dismissedNotifications.contains(id)) {
        item['read'] = read;
        item['readAt'] = read ? _now().toUtc().toIso8601String() : null;
        return Response(204);
      }
    }
    return _error(
      request,
      requestId,
      404,
      GiErrorCodes.notificationNotFound,
      'Notification not found.',
    );
  }

  Response _dismissNotification(Request request, String requestId, String id) {
    for (final item in _notifications) {
      if (item['id'] == id && !_dismissedNotifications.contains(id)) {
        item['read'] = true;
        item['readAt'] = _now().toUtc().toIso8601String();
        _dismissedNotifications.add(id);
        return Response(204);
      }
    }
    return _error(
      request,
      requestId,
      404,
      GiErrorCodes.notificationNotFound,
      'Notification not found.',
    );
  }

  Map<String, Object?> _markAllNotificationsRead(String? homeId) {
    var updated = 0;
    for (final item in _notifications) {
      if (_dismissedNotifications.contains(item['id'])) continue;
      if (homeId != null && item['homeId'] != homeId) continue;
      if (item['read'] != true) {
        item['read'] = true;
        item['readAt'] = _now().toUtc().toIso8601String();
        updated++;
      }
    }
    return {'updated': updated};
  }

  Future<Response> _updateNotificationPreferences(Request request) async {
    final decoded = jsonDecode(await request.readAsString());
    if (decoded is Map<String, Object?> && decoded['items'] is List) {
      for (final raw in decoded['items']! as List) {
        if (raw is! Map<String, Object?>) continue;
        final category = raw['category'];
        if (category is! String ||
            !_notificationPreferences.containsKey(category)) {
          continue;
        }
        final current = _notificationPreferences[category]!;
        for (final key in const [
          'inAppEnabled',
          'pushEnabled',
          'minSeverity',
          'quietStartMin',
          'quietEndMin',
          'utcOffsetMin',
        ]) {
          if (raw.containsKey(key)) current[key] = raw[key];
        }
      }
    }
    return _json(_notificationPreferences.values.toList(growable: false));
  }

  Future<Response> _updateNotificationOverrides(Request request) async {
    final decoded = jsonDecode(await request.readAsString());
    if (decoded is Map<String, Object?> && decoded['items'] is List) {
      for (final raw in decoded['items']! as List) {
        if (raw is! Map<String, Object?>) continue;
        final scopeType = raw['scopeType'];
        if (scopeType is! String) continue;
        final scopeId = scopeType == 'GLOBAL'
            ? '*'
            : '${raw['scopeId'] ?? '*'}';
        final category = '${raw['category'] ?? '*'}';
        final inApp = raw['inAppEnabled'];
        final push = raw['pushEnabled'];
        final minSeverity = raw['minSeverity'];
        _notificationOverrides.removeWhere(
          (row) =>
              row['scopeType'] == scopeType &&
              row['scopeId'] == scopeId &&
              row['category'] == category,
        );
        if (inApp != null || push != null || minSeverity != null) {
          _notificationOverrides.add({
            'scopeType': scopeType,
            'scopeId': scopeId,
            'category': category,
            'inAppEnabled': inApp,
            'pushEnabled': push,
            'minSeverity': minSeverity,
          });
        }
      }
    }
    return _json(_notificationOverrides);
  }

  Future<Response> _claimPairing(
    Request request,
    String requestId,
    _Session session,
  ) async {
    Object? body;
    try {
      body = jsonDecode(await request.readAsString());
    } on FormatException {
      body = null;
    }
    if (body
        case {
          'code': final String code,
          'name': final String name,
          'homeId': final String homeId,
        }
        when name.trim().isNotEmpty && name.trim().length <= 80) {
      _assertHome(
        request,
        requestId,
        session,
        homeId,
        _HomeAction.manageDevices,
      );
      final normal = normalizePairingCode(code);
      final known = _pairings.values.where((p) => p.code == normal);
      if (!isPairingCodeComplete(normal) ||
          normal == '0000-0000' ||
          known.any((p) => !p.isOpen)) {
        throw _refusal(request, requestId, 404, 'PAIRING_CODE_INVALID');
      }
      if (known.firstOrNull case final existing?) {
        return _json(existing.view(), status: 201);
      }
      final pairing = _Pairing(
        _uuid(),
        normal,
        homeId,
        name.trim(),
        body['roomId'] as String?,
        _now(),
      );
      _pairings[pairing.id] = pairing;
      return _json(pairing.view(), status: 201);
    }
    return _error(
      request,
      requestId,
      400,
      'VALIDATION_FAILED',
      'Validation failed.',
    );
  }

  /// `GET` (which moves the pairing on) and `DELETE /device-pairing/{id}`.
  Response _pairing(
    Request request,
    String requestId,
    _Session session,
    Map<String, String> params,
  ) {
    final pairing = _pairings[params['pairingId']];
    if (pairing == null ||
        !_can(_roleIn(session, pairing.homeId), _HomeAction.manageDevices)) {
      throw _refusal(request, requestId, 404, 'PAIRING_NOT_FOUND');
    }
    if (request.method == 'DELETE') {
      if (pairing.isOpen) {
        pairing
          ..state = 'CANCELLED'
          ..failureCode = 'CANCELLED_BY_OWNER';
      }
      return _json(pairing.view());
    }
    final after = pairingConfirmAfter;
    if (pairing.state == 'COMPLETING') {
      pairing
        ..deviceId = _addPaired(pairing)
        ..state = 'COMPLETED';
    } else if (pairing.state == 'AWAITING_CONFIRM' &&
        after != null &&
        !_now().isBefore(pairing.claimedAt.add(after))) {
      pairing.state = 'COMPLETING';
    }
    return _json(pairing.view());
  }

  String _addPaired(_Pairing pairing) {
    final id = _uuid();
    final now = _now().toUtc().toIso8601String();
    final recorded = fixtures.success('DevicesController_list');
    final template =
        ((recorded! as Map<String, Object?>)['items']! as List<Object?>).first!
            as Map<String, Object?>;
    _pairedDevices[id] = {
      ...template,
      'id': id,
      'name': pairing.name,
      'description': null,
      'serialNumber': 'MOCK-$id',
      'manufacturer': 'GI Home',
      'model': 'GI Boiler',
      'firmwareVersion': null,
      'status': 'UNKNOWN',
      'type': 'GENERIC',
      'roomId': pairing.roomId,
      'createdAt': now,
      'updatedAt': now,
      'lastSeenAt': null,
      'enabled': true,
      'communicationMode': 'GI_EDGE_V1',
      'heatingRelayEntityId': null,
      'controlTemperatureEntityId': null,
      'pumpRelayEntityId': null,
      'pumpComparisonEntityId': null,
      'heatingSuspended': false,
      'dryRun': false,
      'activeFaultCount': 0,
      'currentState': null,
    };
    _movedDevices[id] = pairing.homeId;
    return id;
  }

  /// The list-only keys of a device, absent from its details.
  static const _listOnlyKeys = {
    'serialNumber',
    'type',
    'createdAt',
    'updatedAt',
    'activeFaultCount',
    'currentState',
    'capabilities',
  };

  Map<String, Object?> _pairedDetail(Map<String, Object?> item) => {
    ...?fixtures.success('DevicesController_get') as Map<String, Object?>?,
    for (final MapEntry(:key, :value) in item.entries)
      if (!_listOnlyKeys.contains(key)) key: value,
    'status': '${item['status']}'.toLowerCase(),
    'connectivityState': 'UNKNOWN',
    'diagnostics': null,
    'controlStrategy': null,
    'baseControlStrategy': null,
    'pvHeatingConfig': null,
    'pvProductionEntityId': null,
    'pvConsumptionEntityId': null,
    'pvBoostActive': false,
    'configurationVersion': 1,
    'entities': <Object?>[],
    'homeId': _homeOfDevice(item['id']! as String),
  };

  Object? _withPaired(Object? list) {
    if (_pairedDevices.isEmpty || list is! Map<String, Object?>) return list;
    final items = list['items'];
    if (items is! List) return list;
    return {
      ...list,
      'items': [...items, ..._pairedDevices.values],
    };
  }

  Future<Response> _unpair(
    Request request,
    String requestId,
    _Session session,
    String deviceId,
  ) async {
    final paired = _pairedDevices[deviceId];
    final device = paired ?? await _mutableDevice(request, requestId, deviceId);
    _assertHome(
      request,
      requestId,
      session,
      _homeOfDevice(deviceId),
      _HomeAction.manageDevices,
    );
    device['communicationMode'] = 'LEGACY_ESPHOME';
    if (paired != null) {
      paired
        ..['serialNumber'] = null
        ..['status'] = 'OFFLINE';
    } else {
      device['status'] = 'offline';
    }
    return _json({
      'deviceId': deviceId,
      'unpaired': true,
      'cloudIdentityRevoked': true,
    });
  }

  // --- Homes ---------------------------------------------------------------

  final Map<String, String> _createdRoomHomes = {};

  /// Invitations a test hands out: token -> home and role. A token works
  /// once; accepting it removes it.
  final Map<String, ({String homeId, HomeRole role})> invitations = {};

  /// Names given by `PATCH /homes/{homeId}`, by home id.
  final Map<String, String> _homeNames = {};

  /// The homes devices were moved to, by device id.
  final Map<String, String> _movedDevices = {};

  static final _uuidShape = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
    caseSensitive: false,
  );

  Future<Response> _renameHome(
    Request request,
    String requestId,
    _Session session,
    Map<String, String> params,
  ) async {
    final homeId = params['homeId']!;
    final body = await _typedBody(
      request,
      requestId,
      valid: {
        'name': (v) => v is String && v.isNotEmpty && v.runes.length <= 80
            ? null
            : 'name must be 1-80 characters',
      },
      required: const ['name'],
    );
    _assertHome(request, requestId, session, homeId, _HomeAction.manageDevices);
    final name = (body['name']! as String).trim();
    _homeNames[homeId] = name;
    return _json({'id': homeId, 'name': name});
  }

  Future<Response> _moveDevice(
    Request request,
    String requestId,
    _Session session,
    Map<String, String> params,
  ) async {
    final deviceId = params['deviceId']!;
    final body = await _typedBody(
      request,
      requestId,
      valid: {
        'homeId': (v) => v is String && _uuidShape.hasMatch(v)
            ? null
            : 'homeId must be a UUID',
      },
      required: const ['homeId'],
    );
    final from = _deviceExists(deviceId) ? _homeOfDevice(deviceId) : null;
    if (from == null || _roleIn(session, from) == null) {
      return _error(
        request,
        requestId,
        404,
        'DEVICE_NOT_FOUND',
        'Device not found.',
      );
    }
    final target = body['homeId']! as String;
    _assertHome(request, requestId, session, from, _HomeAction.manageDevices);
    _assertHome(request, requestId, session, target, _HomeAction.manageDevices);
    if (from != target) {
      final device = await _mutableDevice(request, requestId, deviceId);
      device['roomId'] = null;
      _movedDevices[deviceId] = target;
    }
    return Response(204);
  }

  /// The members of a home besides the signed-in accounts, by home id and
  /// user id. Every home starts with a member and a viewer.
  late final Map<String, Map<String, Map<String, Object?>>> _otherMembers = {
    for (final home in homes)
      home.id: {
        'mock-member-${home.id}': _memberRow(
          'mock-member-${home.id}',
          HomeRole.member,
          'anna@example.test',
          'Anna',
          'Kowalska',
        ),
        'mock-viewer-${home.id}': _memberRow(
          'mock-viewer-${home.id}',
          HomeRole.viewer,
          'jan@example.test',
          null,
          null,
        ),
      },
  };

  static Map<String, Object?> _memberRow(
    String userId,
    HomeRole role,
    String email,
    String? firstName,
    String? lastName,
  ) => {
    'userId': userId,
    'role': role.name.toUpperCase(),
    'email': email,
    'firstName': firstName,
    'lastName': lastName,
  };

  /// The rows of `GET /homes/:homeId/members`: the signed-in account and the
  /// other members of the home.
  List<Map<String, Object?>> _membersOf(_Session session, String homeId) {
    final role = _roleIn(session, homeId);
    return [
      if (role != null)
        _memberRow(
          session.user['id']! as String,
          role,
          session.user['email']! as String,
          session.user['firstName'] as String?,
          session.user['lastName'] as String?,
        ),
      ...?_otherMembers[homeId]?.values,
    ];
  }

  Response _members(
    Request request,
    String requestId,
    _Session session,
    Map<String, String> params,
  ) {
    final homeId = params['homeId']!;
    // Only an owner manages members; in this mock that is the same check as
    // managing devices.
    _assertHome(request, requestId, session, homeId, _HomeAction.manageDevices);
    return _json(_membersOf(session, homeId));
  }

  Future<Response> _acceptInvitation(
    Request request,
    String requestId,
    _Session session,
  ) async {
    final body = await _typedBody(
      request,
      requestId,
      valid: {'token': (v) => v is String ? null : 'token must be a string'},
      required: const ['token'],
    );
    final invitation = invitations[body['token']];
    if (invitation == null) {
      return _error(
        request,
        requestId,
        404,
        'INVITE_INVALID',
        'The invitation is invalid, expired or not addressed to you.',
      );
    }
    invitations.remove(body['token']);
    // An existing membership is never downgraded.
    final existing = _roleIn(session, invitation.homeId);
    if (existing == null) {
      setMembership(
        session.user['email']! as String,
        invitation.homeId,
        invitation.role,
      );
    }
    return _json({
      'homeId': invitation.homeId,
      'role': (existing ?? invitation.role).name.toUpperCase(),
    });
  }

  int _ownersOf(_Session session, String homeId) =>
      _membersOf(session, homeId).where((m) => m['role'] == 'OWNER').length;

  Response _memberNotFound(Request request, String requestId) =>
      _error(request, requestId, 404, 'MEMBER_NOT_FOUND', 'Member not found.');

  Response _lastOwner(Request request, String requestId) => _error(
    request,
    requestId,
    409,
    'LAST_OWNER',
    'A home must keep at least one owner.',
  );

  Future<Response> _changeMemberRole(
    Request request,
    String requestId,
    _Session session,
    Map<String, String> params,
  ) async {
    final homeId = params['homeId']!;
    final userId = params['userId']!;
    _assertHome(request, requestId, session, homeId, _HomeAction.manageDevices);
    final body = await _typedBody(
      request,
      requestId,
      valid: {
        'role': (v) => v == 'OWNER' || v == 'MEMBER' || v == 'VIEWER'
            ? null
            : 'role must be one of OWNER, MEMBER, VIEWER',
      },
      required: const ['role'],
    );
    final role = HomeRole.values.byName(
      (body['role']! as String).toLowerCase(),
    );
    final target = _membersOf(
      session,
      homeId,
    ).where((m) => m['userId'] == userId).firstOrNull;
    if (target == null) return _memberNotFound(request, requestId);
    if (target['role'] == 'OWNER' &&
        role != HomeRole.owner &&
        _ownersOf(session, homeId) <= 1) {
      return _lastOwner(request, requestId);
    }
    if (userId == session.user['id']) {
      setMembership(session.user['email']! as String, homeId, role);
    } else {
      _otherMembers[homeId]![userId]!['role'] = role.name.toUpperCase();
    }
    return Response(204);
  }

  Response _removeMember(
    Request request,
    String requestId,
    _Session session,
    Map<String, String> params,
  ) {
    final homeId = params['homeId']!;
    final userId = params['userId']!;
    final leaving = userId == session.user['id'];
    if (leaving) {
      if (_roleIn(session, homeId) == null) {
        throw _refusal(request, requestId, 404, 'HOME_NOT_FOUND');
      }
    } else {
      _assertHome(
        request,
        requestId,
        session,
        homeId,
        _HomeAction.manageDevices,
      );
    }
    final target = _membersOf(
      session,
      homeId,
    ).where((m) => m['userId'] == userId).firstOrNull;
    if (target == null) return _memberNotFound(request, requestId);
    if (target['role'] == 'OWNER' && _ownersOf(session, homeId) <= 1) {
      return _lastOwner(request, requestId);
    }
    if (leaving) {
      setMembership(session.user['email']! as String, homeId, null);
    } else {
      _otherMembers[homeId]!.remove(userId);
    }
    return Response(204);
  }

  /// `GET /devices/{id}/events`: a deterministic journal, newest first; the
  /// synthetic boiler has more entries than a first page holds.
  Response _deviceEvents(Request request, String requestId, String id) {
    if (!_deviceExists(id)) {
      return _error(
        request,
        requestId,
        404,
        'DEVICE_NOT_FOUND',
        'Device not found.',
      );
    }
    final limit = int.tryParse(request.url.queryParameters['limit'] ?? '100');
    if (limit == null || limit < 1 || limit > 500) {
      return _error(
        request,
        requestId,
        400,
        'VALIDATION_FAILED',
        'Validation failed.',
        details: {
          'limit': ['limit must be between 1 and 500'],
        },
      );
    }
    final total = _hasShadowBoiler && id == ShadowBoiler.id ? 160 : 12;
    final now = _now().toUtc();
    return _json({
      'deviceId': id,
      'events': [
        for (var i = 0; i < total && i < limit; i++)
          _eventAt(id, i, total, now),
      ],
    });
  }

  static const _eventKinds = [
    ('INFO', 'NETWORK', 'WIFI_CONNECTED'),
    ('INFO', 'SYSTEM', 'BOOT_COMPLETE'),
    ('NOTICE', 'CONFIG', 'CONFIG_SYNCED'),
    ('WARNING', 'SENSORS', 'SENSOR_TIMEOUT'),
    ('INFO', 'HEATING', 'HEATING_CYCLE_STARTED'),
    ('ERROR', 'RELAY', 'RELAY_FEEDBACK_MISMATCH'),
  ];

  static Map<String, Object?> _eventAt(
    String deviceId,
    int i,
    int total,
    DateTime now,
  ) {
    final (severity, module, code) = _eventKinds[i % _eventKinds.length];
    final sourceId = total - i;
    return {
      'id': '$deviceId-event-$sourceId',
      'sourceEventId': '$sourceId',
      'deviceTimestampMs': '${sourceId * 60000}',
      'severity': severity,
      'module': module,
      'code': code,
      'payloadHex': '',
      'receivedAt': now
          .subtract(Duration(minutes: 7 + i * 23))
          .toIso8601String(),
    };
  }

  static bool _can(HomeRole? role, _HomeAction action) => switch (role) {
    HomeRole.owner => true,
    HomeRole.member => action != _HomeAction.manageDevices,
    HomeRole.viewer || HomeRole.service => action == _HomeAction.read,
    HomeRole.unknown || null => false,
  };

  HomeRole? _roleIn(_Session session, String homeId) {
    if (!homes.any((h) => h.id == homeId)) return null;
    final roles = _memberships[session.user['email']];
    return roles == null ? HomeRole.owner : roles[homeId];
  }

  List<String> _homeIdsOf(_Session session, _HomeAction action) => [
    for (final home in homes)
      if (_can(_roleIn(session, home.id), action)) home.id,
  ];

  List<Map<String, Object?>> _homesOf(_Session session) => [
    for (final home in homes)
      if (_roleIn(session, home.id) case final role?)
        {
          'id': home.id,
          'name': _homeNames[home.id] ?? home.name,
          'role': role.name.toUpperCase(),
        },
  ]..sort((a, b) => (a['name']! as String).compareTo(b['name']! as String));

  String _homeOf(Set<String> Function(MockHome home) ids, Object? id) =>
      homes.where((h) => ids(h).contains(id)).firstOrNull?.id ?? homes.first.id;

  String _homeOfDevice(String id) =>
      _movedDevices[id] ?? _homeOf((h) => h.deviceIds, id);

  String _homeOfRoom(Map<String, Object?> room) =>
      _createdRoomHomes[room['id']] ?? _homeOf((h) => h.roomIds, room['id']);

  String _homeOfAutomation(Map<String, Object?> rule) =>
      _homeOf((h) => h.automationIds, rule['id']);

  /// The rows of the homes the account can read, narrowed to [homeId], each
  /// with its `homeId`.
  List<Map<String, Object?>> _scoped(
    Iterable<Map<String, Object?>> rows,
    _Session session,
    String? homeId,
    String Function(Map<String, Object?> row) homeOf,
  ) {
    final readable = _homeIdsOf(session, _HomeAction.read);
    return [
      for (final row in rows)
        if (homeOf(row) case final home
            when readable.contains(home) && (homeId == null || home == homeId))
          {...row, 'homeId': home},
    ];
  }

  Object? _scopedDevices(Object? list, _Session session, String? homeId) {
    if (list is! Map<String, Object?> || list['items'] is! List) return list;
    final items = _scoped(
      (list['items']! as List).cast<Map<String, Object?>>(),
      session,
      homeId,
      (row) => _homeOfDevice(row['id']! as String),
    );
    return {
      ...list,
      'items': items,
      'total': items.length,
      'totalPages': items.isEmpty ? 0 : 1,
    };
  }

  _Reply _refusal(Request request, String requestId, int status, String code) =>
      _Reply(_error(request, requestId, status, code, code));

  /// `404 HOME_NOT_FOUND` without a role in [homeId], `403 HOME_FORBIDDEN`
  /// when the role lacks [action].
  void _assertHome(
    Request request,
    String requestId,
    _Session session,
    String homeId,
    _HomeAction action,
  ) {
    final role = _roleIn(session, homeId);
    if (role == null) {
      throw _refusal(request, requestId, 404, 'HOME_NOT_FOUND');
    }
    if (!_can(role, action)) {
      throw _refusal(request, requestId, 403, 'HOME_FORBIDDEN');
    }
  }

  /// The home a new room goes to: the named one, else the only owned one.
  String _creationHome(
    Request request,
    String requestId,
    _Session session,
    String? requested,
  ) {
    if (requested != null) {
      _assertHome(
        request,
        requestId,
        session,
        requested,
        _HomeAction.manageDevices,
      );
      return requested;
    }
    final owned = [
      for (final home in homes)
        if (_roleIn(session, home.id) == HomeRole.owner) home.id,
    ];
    if (owned.length != 1) {
      throw _refusal(request, requestId, 422, 'HOME_REQUIRED');
    }
    return owned.single;
  }

  static const List<Endpoint> _homeLevelReads = [
    GiEndpoints.weatherCurrent,
    GiEndpoints.weatherHourly,
    GiEndpoints.weatherDaily,
    GiEndpoints.weatherRefresh,
    GiEndpoints.solarCurrent,
    GiEndpoints.pvForecast,
  ];

  static const _controlWrites = {
    'DeviceEspHomeSyncController_setSwitchState',
    'HeatingScheduleController_create',
    'HeatingScheduleController_update',
    'HeatingScheduleController_remove',
  };

  /// The home checks of one request, before its body is looked at.
  void _checkAccess(
    Request request,
    String requestId,
    Endpoint endpoint,
    Map<String, String> params,
    _Access access,
    String? homeId,
  ) {
    final session = access.session;
    if (_homeLevelReads.any((e) => e.id == endpoint.id)) {
      if (homeId != null) {
        _assertHome(request, requestId, session, homeId, _HomeAction.read);
      } else if (_homeIdsOf(session, _HomeAction.read).length != 1) {
        throw _refusal(request, requestId, 422, 'HOME_REQUIRED');
      }
      return;
    }
    if (endpoint.path.startsWith('/devices/{id}')) {
      final id = params['id']!;
      if (!_deviceExists(id)) return;
      final role = _roleIn(session, _homeOfDevice(id));
      if (role == null) {
        throw _refusal(request, requestId, 404, 'DEVICE_NOT_FOUND');
      }
      final action = endpoint.method == HttpMethod.get
          ? _HomeAction.read
          : _controlWrites.contains(endpoint.id)
          ? _HomeAction.control
          : _HomeAction.manageDevices;
      if (!_can(role, action)) {
        throw _refusal(request, requestId, 403, 'HOME_FORBIDDEN');
      }
    } else if (endpoint.path.startsWith('/rooms/{id}')) {
      final room = _rooms.where((r) => r['id'] == params['id']).firstOrNull;
      if (room == null) return;
      _assertHome(
        request,
        requestId,
        session,
        _homeOfRoom(room),
        _HomeAction.manageDevices,
      );
    } else if (endpoint.path.startsWith('/automations/{id}')) {
      final rule = _automations
          .where((r) => r['id'] == params['id'])
          .firstOrNull;
      if (rule == null) return;
      final role = _roleIn(session, _homeOfAutomation(rule));
      if (!_can(role, _HomeAction.manageDevices)) {
        throw _refusal(request, requestId, 404, 'AUTOMATION_NOT_FOUND');
      }
    }
  }

  bool _deviceExists(String id) {
    if (_hasShadowBoiler && id == ShadowBoiler.id) return true;
    final list = fixtures.success('DevicesController_list');
    final items = list is Map<String, Object?> ? list['items'] : null;
    return [
      if (items is List) ...items,
      ...fixtures.successCases('DevicesController_get'),
    ].any((d) => d is Map<String, Object?> && d['id'] == id);
  }

  _Access _authenticate(Request request, String requestId) {
    final header = request.headers[HttpHeaders.authorizationHeader];
    if (header == null || !header.startsWith('Bearer ')) {
      throw _Reply(
        _error(
          request,
          requestId,
          401,
          'AUTH_UNAUTHORIZED',
          'Authentication required.',
        ),
      );
    }
    final access = _accessTokens[header.substring('Bearer '.length).trim()];
    if (access == null) {
      throw _Reply(
        _error(
          request,
          requestId,
          401,
          'AUTH_ACCESS_TOKEN_INVALID',
          'Access token is invalid.',
        ),
      );
    }
    if (!_now().isBefore(access.expiresAt)) {
      throw _Reply(
        _error(
          request,
          requestId,
          401,
          'AUTH_ACCESS_TOKEN_EXPIRED',
          'Access token has expired.',
        ),
      );
    }
    if (access.session.revoked) {
      throw _Reply(
        _error(
          request,
          requestId,
          401,
          'AUTH_SESSION_REVOKED',
          'Session is no longer active.',
        ),
      );
    }
    return access;
  }

  Future<Response> _login(Request request, String requestId) async {
    final body = await _body(
      request,
      requestId,
      required: const ['email', 'password'],
    );
    final email = body['email']! as String;
    final given = body['password']! as String;
    if (!email.contains('@') || (password != null && given != password)) {
      return _error(
        request,
        requestId,
        401,
        'AUTH_INVALID_CREDENTIALS',
        'Invalid email or password.',
      );
    }
    final login =
        fixtures.success('AuthController_login') as Map<String, Object?>? ??
        const {};
    final user = {
      ...?login['user'] as Map<String, Object?>?,
      'email': email,
      'role': ?_instanceRoles[email]?.name.toUpperCase(),
    };
    final session = _Session(
      _uuid(),
      user,
      given,
      _refreshValue(),
      _now().toUtc(),
    );
    _sessions.add(session);
    _sessionsByRefresh[session.refresh] = session;
    return _tokens(request, session, user: user);
  }

  bool _isMobile(Request request) =>
      mode == MockCoreMode.current &&
      request.headers['x-gi-client'] == 'mobile';

  /// The answer of a login or refresh: the refresh token in the body for a
  /// mobile client, else in the cookie.
  Response _tokens(
    Request request,
    _Session session, {
    Map<String, Object?>? user,
  }) {
    final mobile = _isMobile(request);
    final left = session.createdAt.add(sessionTtl).difference(_now().toUtc());
    return _json(
      {
        'accessToken': _issueAccess(session),
        'expiresIn': accessTokenTtl.inSeconds,
        'user': ?user,
        if (mobile) 'refreshToken': session.refresh,
        if (mobile)
          'refreshExpiresIn': max(1, (left.inMilliseconds / 1000).ceil()),
      },
      headers: {if (!mobile) 'set-cookie': _setCookie(session.refresh)},
    );
  }

  Future<Response> _refresh(Request request, String requestId) async {
    String? value;
    if (_isMobile(request)) {
      try {
        if (jsonDecode(await request.readAsString()) case {
          'refreshToken': final String token,
        }) {
          value = token;
        }
      } on FormatException {
        // No usable token.
      }
    } else {
      value = _cookie(request.headers[HttpHeaders.cookieHeader]);
    }
    final session = value == null ? null : _sessionsByRefresh[value];
    Response fail(String code, String message) =>
        _error(request, requestId, 401, code, message);
    Response invalid() =>
        fail('AUTH_REFRESH_TOKEN_INVALID', 'Refresh token is invalid.');
    if (session == null) return invalid();
    final current = mode == MockCoreMode.current;
    if (current &&
        !_now().toUtc().isBefore(session.createdAt.add(sessionTtl))) {
      session.revoked = true;
    }
    if (session.revoked) {
      return fail('AUTH_SESSION_REVOKED', 'Session is no longer active.');
    }
    if (session.refresh != value) {
      if (current && session.previousRefresh != value) return invalid();
      session.revoked = true; // Reuse revokes the whole family, as in Core.
      return fail(
        'AUTH_REFRESH_TOKEN_REUSED',
        'Refresh token has already been used.',
      );
    }
    session
      ..previousRefresh = session.refresh
      ..refresh = _refreshValue();
    _sessionsByRefresh[session.refresh] = session;
    return _tokens(request, session);
  }

  Future<Response> _changePassword(
    Request request,
    String requestId,
    _Session session,
  ) async {
    final body = await _body(
      request,
      requestId,
      required: const ['currentPassword', 'newPassword'],
    );
    if (password != null && body['currentPassword'] != password) {
      return _error(
        request,
        requestId,
        401,
        'AUTH_INVALID_CREDENTIALS',
        'Invalid email or password.',
      );
    }
    if (password != null) password = body['newPassword']! as String;
    var revoked = 0;
    for (final other in _sessions) {
      if (identical(other, session) || other.revoked) continue;
      other.revoked = true;
      revoked++;
    }
    return _json({
      ...?fixtures.success('UsersController_changePassword')
          as Map<String, Object?>?,
      'revokedSessions': revoked,
    });
  }

  /// [body] with the device's `homeId`, on a GI Core with homes.
  Object? _withHome(Object? body, String deviceId) =>
      mode == MockCoreMode.current && body is Map<String, Object?>
      ? {...body, 'homeId': _homeOfDevice(deviceId)}
      : body;

  bool get _hasShadowBoiler => shadowBoiler && mode == MockCoreMode.current;

  /// [list] with the synthetic boiler appended, when it is enabled.
  Object? _withBoiler(Object? list) {
    if (!_hasShadowBoiler || list is! Map<String, Object?>) return list;
    final items = list['items'];
    if (items is! List || items.isEmpty) return list;
    return {
      ...list,
      'items': [
        ...items,
        ShadowBoiler.listItem(items.first as Map<String, Object?>, _now()),
      ],
    };
  }

  /// `GET /devices/{id}/boiler/config`: the synthetic boiler's, or the
  /// answer for a device that publishes no configuration.
  Response _boilerConfig(Request request, String requestId, String id) {
    if (_hasShadowBoiler && id == ShadowBoiler.id) {
      return _json(ShadowBoiler.config(_homeOfDevice(id), _now()));
    }
    if (!_deviceExists(id)) {
      return _error(
        request,
        requestId,
        404,
        'DEVICE_NOT_FOUND',
        'Device not found.',
      );
    }
    return _json({
      ...ShadowBoiler.config(_homeOfDevice(id), _now()),
      'deviceId': id,
      'supported': false,
      'revision': null,
      'syncedAt': null,
      'deviceOnline': false,
      'fields': <Object?>[],
      'diagnostics': <String, Object?>{},
      'weather': <String, Object?>{
        for (final key in const [
          'forecastState',
          'forecastWeight',
          'forecastBiasC',
          'forecastAppliedBiasC',
          'forecastSpreadC',
          'forecastSamples',
          'forecastOutdoorC',
          'measuredOutdoorC',
          'predictedOutdoorC',
          'hypotheticalSupplyTargetC',
          'rawSupplyTargetC',
          'decisionReason',
          'sentToDevice',
        ])
          key: null,
      },
    });
  }

  Response _device(Request request, String requestId, String id) {
    if (_pairedDevices[id] case final item?) {
      return _json(_pairedDetail(item));
    }
    Response reply(Object? body) => _json(_withHome(_freshen(body), id));
    if (_changed[id] case final changed?) return reply(changed);
    const detailId = 'DevicesController_get';
    if (_hasShadowBoiler && id == ShadowBoiler.id) {
      final template =
          fixtures.json[detailId]?['no_room_no_entities'] ??
          fixtures.success(detailId);
      if (template is Map<String, Object?>) {
        return reply(ShadowBoiler.detail(template, _now()));
      }
    }
    for (final detail in fixtures.successCases(detailId)) {
      if (detail is Map<String, Object?> && detail['id'] == id) {
        return reply(detail);
      }
    }
    final list = fixtures.success('DevicesController_list');
    final items = list is Map<String, Object?> ? list['items'] : null;
    // The plainest recorded detail; other details carry a device's own
    // strategy and diagnostics.
    final template =
        fixtures.json[detailId]?['no_room_no_entities'] ??
        fixtures.success(detailId);
    if (items is List && template is Map<String, Object?>) {
      for (final item in items) {
        if (item is Map<String, Object?> && item['id'] == id) {
          // Only the detail's own fields: the list has fields the detail
          // does not (strict decoding would reject them).
          return reply({
            for (final MapEntry(:key, :value) in template.entries)
              key: item.containsKey(key) ? item[key] : value,
            'entities': <Object?>[],
          });
        }
      }
    }
    return _error(
      request,
      requestId,
      404,
      'DEVICE_NOT_FOUND',
      'Device not found.',
    );
  }

  /// The device's details as the writes see them, or a 404 reply.
  Future<Map<String, Object?>> _mutableDevice(
    Request request,
    String requestId,
    String id,
  ) async {
    if (_changed[id] case final changed?) return changed;
    final response = _device(request, requestId, id);
    final body = jsonDecode(await response.readAsString());
    if (response.statusCode != 200) {
      throw _Reply(_json(body, status: response.statusCode));
    }
    // `homeId` is added to each answer, never stored.
    return _changed[id] = (body as Map<String, Object?>)..remove('homeId');
  }

  /// Reads a JSON object body whose fields all pass [valid] (name -> check
  /// returning an error or null), with every [required] name present and
  /// no other.
  Future<Map<String, Object?>> _typedBody(
    Request request,
    String requestId, {
    required Map<String, String? Function(Object? value)> valid,
    List<String> required = const [],
  }) async {
    Object? json;
    try {
      json = jsonDecode(await request.readAsString());
    } on FormatException {
      json = null;
    }
    final details = <String, List<String>>{};
    if (json is! Map<String, Object?>) {
      details['body'] = ['body must be a JSON object'];
    } else {
      for (final name in required) {
        if (!json.containsKey(name)) details[name] = ['$name is required'];
      }
      for (final MapEntry(:key, :value) in json.entries) {
        final check = valid[key];
        final error = check == null
            ? 'property $key should not exist'
            : check(value);
        if (error != null) details[key] = [error];
      }
    }
    if (details.isNotEmpty) {
      throw _Reply(
        _error(
          request,
          requestId,
          400,
          'VALIDATION_FAILED',
          'Validation failed.',
          details: details,
        ),
      );
    }
    return json! as Map<String, Object?>;
  }

  static String? Function(Object?) _boolean(String name) =>
      (value) => value is bool ? null : '$name must be a boolean value';

  static String? Function(Object?) _number(String name, num min, num max) =>
      (value) => value is num && value >= min && value <= max
      ? null
      : '$name must be a number within $min and $max';

  Future<Response> _setSwitchState(
    Request request,
    String requestId,
    String deviceId,
    String entityId,
  ) async {
    final body = await _typedBody(
      request,
      requestId,
      valid: {'state': _boolean('state')},
      required: const ['state'],
    );
    final requested = body['state']! as bool;
    final device = await _mutableDevice(request, requestId, deviceId);
    Response fail(int status, String code, String message) =>
        _error(request, requestId, status, code, message);

    final entity = (device['entities'] as List? ?? const [])
        .whereType<Map<String, Object?>>()
        .where((e) => e['id'] == entityId)
        .firstOrNull;
    if (entity == null) {
      return fail(
        404,
        'DEVICE_ENTITY_NOT_FOUND',
        'Switch entity was not found on this device.',
      );
    }
    final isSwitch = entity['domain'] == 'switch';
    if (requested && device['heatingSuspended'] == true && isSwitch) {
      return fail(409, 'HEATING_SUSPENDED', 'Heating is suspended.');
    }
    if (!isSwitch || entity['writable'] != true) {
      return fail(
        422,
        'ENTITY_NOT_WRITABLE',
        'Entity is not a writable switch.',
      );
    }
    if (entity['enabled'] != true) {
      return fail(409, 'ENTITY_DISABLED', 'Entity is disabled.');
    }
    if (device['status'] != 'online' || entity['availability'] != true) {
      return fail(503, 'DEVICE_OFFLINE', 'Device is offline.');
    }

    final at = _now().toUtc().toIso8601String();
    if (device['communicationMode'] == 'GI_EDGE_V1') {
      // Fire and forget: a dry run writes nothing and answers the OLD
      // value; otherwise the entity is written before the controller acts.
      final dryRun = device['dryRun'] == true;
      final old = entity['value'];
      if (!dryRun) {
        entity
          ..['value'] = requested
          ..['lastSeenAt'] = at;
      }
      return _json({
        'entityId': entityId,
        'state': dryRun ? old : requested,
        'availability': entity['availability'],
        'confirmedAt': at,
      });
    }
    if (switchFailure case final code?) {
      return fail(switchFailures[code] ?? 502, code, 'Command failed: $code');
    }
    entity
      ..['value'] = requested
      ..['availability'] = true
      ..['lastSeenAt'] = at;
    return _json({
      'entityId': entityId,
      'state': requested,
      'availability': true,
      'confirmedAt': at,
    });
  }

  Future<Response> _updateDevice(
    Request request,
    String requestId,
    String deviceId,
  ) async {
    final body = await _typedBody(
      request,
      requestId,
      valid: {
        'heatingSuspended': _boolean('heatingSuspended'),
        'dryRun': _boolean('dryRun'),
        'roomId': _roomIdField,
      },
    );
    final roomId = body['roomId'];
    if (roomId is String &&
        !_rooms.any(
          (r) =>
              r['id'] == roomId &&
              (mode == MockCoreMode.legacy ||
                  _homeOfRoom(r) == _homeOfDevice(deviceId)),
        )) {
      return _error(
        request,
        requestId,
        404,
        'ROOM_NOT_FOUND',
        'Room not found.',
      );
    }
    final device = await _mutableDevice(request, requestId, deviceId);
    device.addAll(body);
    _reconcileSchedules(device);
    if (device['heatingSuspended'] == true) {
      for (final entity in device['entities'] as List? ?? const []) {
        if (entity is Map<String, Object?> && entity['domain'] == 'switch') {
          entity['value'] = false;
        }
      }
    }

    // The list-item shape (DeviceResponseDto), not the details.
    final list = fixtures.success('DevicesController_list');
    final items = list is Map<String, Object?> ? list['items'] : null;
    final listed = (items is List ? items : const <Object?>[])
        .whereType<Map<String, Object?>>()
        .where((i) => i['id'] == deviceId)
        .firstOrNull;
    final item =
        listed ??
        fixtures.success('DevicesController_update')! as Map<String, Object?>;
    return _json(
      _withHome(
        _freshen({
          ...item,
          'id': deviceId,
          'heatingSuspended': device['heatingSuspended'],
          'dryRun': device['dryRun'],
          if (device.containsKey('roomId')) 'roomId': device['roomId'],
        }),
        deviceId,
      ),
    );
  }

  // --- Rooms and automations (v1.1) ---------------------------------------

  /// The rooms, seeded from the recorded list on first use.
  late final List<Map<String, Object?>> _rooms = [
    for (final row
        in (fixtures.success('RoomsController_list') as List?) ?? const [])
      if (row is Map<String, Object?>) row,
  ];

  /// The rules, seeded from the recorded list (the hand-written
  /// `rules_handwritten` case) on first use.
  late final List<Map<String, Object?>> _automations = [
    for (final row
        in (fixtures.json['AutomationsController_list']?['rules_handwritten']
                as List?) ??
            const [])
      if (row is Map<String, Object?>) Map<String, Object?>.of(row),
  ];

  List<Map<String, Object?>> _sortedRooms() => [..._rooms]
    ..sort((a, b) {
      final byOrder = (a['sortOrder']! as int).compareTo(
        b['sortOrder']! as int,
      );
      return byOrder != 0
          ? byOrder
          : (a['name']! as String).compareTo(b['name']! as String);
    });

  static String? Function(Object?) _roomName(String name) =>
      (value) =>
          value is String &&
              value.trim().isNotEmpty &&
              value.trim().length <= 120
          ? null
          : '$name must be between 1 and 120 characters';

  static String? _roomDescription(Object? value) =>
      value == null || (value is String && value.trim().length <= 500)
      ? null
      : 'description must be at most 500 characters';

  static String? _roomSortOrder(Object? value) =>
      value is int && value >= 0 && value <= 10000
      ? null
      : 'sortOrder must be an integer within 0 and 10000';

  Future<Response> _createRoom(
    Request request,
    String requestId,
    _Session session,
  ) async {
    final current = mode == MockCoreMode.current;
    final body = await _typedBody(
      request,
      requestId,
      valid: {
        if (current)
          'homeId': (v) => v is String ? null : 'homeId must be a UUID',
        'name': _roomName('name'),
        'description': (v) =>
            v == null ? 'description must be a string' : _roomDescription(v),
        'sortOrder': _roomSortOrder,
      },
      required: const ['name'],
    );
    final homeId = current
        ? _creationHome(
            request,
            requestId,
            session,
            body['homeId'] as String? ?? request.url.queryParameters['homeId'],
          )
        : null;
    final name = (body['name']! as String).trim();
    if (_rooms.any(
      (r) => r['name'] == name && (!current || _homeOfRoom(r) == homeId),
    )) {
      return _error(
        request,
        requestId,
        409,
        'ROOM_NAME_EXISTS',
        'Room name exists.',
      );
    }
    final description = (body['description'] as String?)?.trim();
    final stamp = _now().toUtc().toIso8601String();
    final row = <String, Object?>{
      'id': _uuid(),
      'name': name,
      'description': description == null || description.isEmpty
          ? null
          : description,
      'sortOrder': body['sortOrder'] ?? 0,
      'createdAt': stamp,
      'updatedAt': stamp,
    };
    _rooms.add(row);
    if (homeId != null) _createdRoomHomes[row['id']! as String] = homeId;
    return _json(current ? {...row, 'homeId': homeId} : row, status: 201);
  }

  Future<Response> _updateRoom(
    Request request,
    String requestId,
    String id,
  ) async {
    if (!_uuidPattern.hasMatch(id)) {
      return _error(
        request,
        requestId,
        400,
        'HTTP_400',
        'Validation failed (uuid is expected)',
      );
    }
    final body = await _typedBody(
      request,
      requestId,
      valid: {
        'name': _roomName('name'),
        'description': _roomDescription,
        'sortOrder': _roomSortOrder,
      },
    );
    final room = _rooms.where((r) => r['id'] == id).firstOrNull;
    if (room == null) {
      return _error(
        request,
        requestId,
        404,
        'ROOM_NOT_FOUND',
        'Room not found.',
      );
    }
    final name = (body['name'] as String?)?.trim();
    if (name != null &&
        _rooms.any(
          (r) =>
              r['name'] == name &&
              r['id'] != id &&
              (mode == MockCoreMode.legacy ||
                  _homeOfRoom(r) == _homeOfRoom(room)),
        )) {
      return _error(
        request,
        requestId,
        409,
        'ROOM_NAME_EXISTS',
        'Room name exists.',
      );
    }
    if (name != null) room['name'] = name;
    if (body.containsKey('description')) {
      final text = (body['description'] as String?)?.trim();
      room['description'] = text == null || text.isEmpty ? null : text;
    }
    if (body.containsKey('sortOrder')) room['sortOrder'] = body['sortOrder'];
    room['updatedAt'] = _now().toUtc().toIso8601String();
    return _json(
      mode == MockCoreMode.current
          ? {...room, 'homeId': _homeOfRoom(room)}
          : room,
    );
  }

  Future<Response> _setAutomationEnabled(
    Request request,
    String requestId,
    String id,
  ) async {
    final body = await _typedBody(
      request,
      requestId,
      valid: {'enabled': _boolean('enabled')},
      required: const ['enabled'],
    );
    final rule = _automations.where((r) => r['id'] == id).firstOrNull;
    if (rule == null) {
      return _error(
        request,
        requestId,
        404,
        'AUTOMATION_NOT_FOUND',
        'Automation not found.',
      );
    }
    rule
      ..['enabled'] = body['enabled']
      ..['lastError'] = null
      ..['updatedAt'] = _now().toUtc().toIso8601String();
    // Core's update has no `include`: no executions.
    return _json({
      for (final MapEntry(:key, :value) in rule.entries)
        if (key != 'executions') key: value,
      if (mode == MockCoreMode.current) 'homeId': _homeOfAutomation(rule),
    });
  }

  Response _deleteAutomation(Request request, String requestId, String id) {
    final rule = _automations.where((r) => r['id'] == id).firstOrNull;
    if (rule == null) {
      return _error(
        request,
        requestId,
        404,
        'AUTOMATION_NOT_FOUND',
        'Automation not found.',
      );
    }
    _automations.remove(rule);
    return _json({'deleted': true});
  }

  /// The `PATCH /devices/{id}` `roomId` field: a UUID or null.
  static String? _roomIdField(Object? value) =>
      value == null || (value is String && _uuidPattern.hasMatch(value))
      ? null
      : 'roomId must be a UUID';

  /// The device list with the rooms assigned by `PATCH /devices/{id}`.
  Object? _withRoomIds(Object? list) {
    if (list is! Map<String, Object?> || list['items'] is! List) return list;
    return {
      ...list,
      'items': [
        for (final item in list['items']! as List)
          if (item is Map<String, Object?> &&
              _changed[item['id']]?.containsKey('roomId') == true)
            {...item, 'roomId': _changed[item['id']]!['roomId']}
          else
            item,
      ],
    };
  }

  Future<Response> _updateControlStrategy(
    Request request,
    String requestId,
    String deviceId,
  ) async {
    final body = await _typedBody(
      request,
      requestId,
      valid: {
        'targetTemperatureCelsius': _number('targetTemperatureCelsius', 0, 100),
        'hysteresisCelsius': _number('hysteresisCelsius', 1, 20),
        'mode': (value) => const ['AUTO', 'OFF', 'MANUAL'].contains(value)
            ? null
            : 'mode must be one of the following values: AUTO, OFF, MANUAL',
      },
      required: const ['targetTemperatureCelsius', 'hysteresisCelsius', 'mode'],
    );
    final device = await _mutableDevice(request, requestId, deviceId);
    device['baseControlStrategy'] = body;
    _reconcileSchedules(device);
    return _json({
      'controlStrategy': device['controlStrategy'],
      'baseControlStrategy': device['baseControlStrategy'],
      'configurationVersion': device['configurationVersion'],
    });
  }

  /// GI Core's reconcile without schedules: the effective strategy is the
  /// base, with mode OFF while suspended; every pass bumps the version.
  static void _reconcile(Map<String, Object?> device) {
    final base = device['baseControlStrategy'];
    if (base is Map<String, Object?>) {
      device['controlStrategy'] = {
        ...base,
        if (device['heatingSuspended'] == true) 'mode': 'OFF',
      };
    }
    final version = device['configurationVersion'];
    device['configurationVersion'] = (version is int ? version : 0) + 1;
  }

  String _clearCookie() =>
      fixtures.text['AuthController_logout']?['ok.set-cookie.txt'] ??
      '$cookieName=; Path=$_cookiePath; '
          'Expires=Thu, 01 Jan 1970 00:00:00 GMT; HttpOnly; SameSite=Lax';

  Map<String, Object?> _profile(_Session session) => {
    ...?fixtures.success('UsersController_getProfile') as Map<String, Object?>?,
    ..._identity(session.user),
    ..._profilePatch,
  };

  Future<Response> _updateProfile(
    Request request,
    String requestId,
    _Session session,
  ) async {
    String? Function(Object?) text(String name, int min) =>
        (value) =>
            value is String &&
                value.trim().length >= min &&
                value.trim().length <= 100
            ? null
            : '$name must be a string of $min to 100 characters';
    final body = await _typedBody(
      request,
      requestId,
      valid: {
        'firstName': text('firstName', 1),
        'lastName': text('lastName', 0),
        'locale': (value) =>
            value is String &&
                RegExp(r'^[A-Za-z]{2,3}(-[A-Za-z0-9]{2,8})*$').hasMatch(value)
            ? null
            : 'locale must be locale',
      },
    );
    for (final MapEntry(:key, :value) in body.entries) {
      final trimmed = (value! as String).trim();
      _profilePatch[key] = key == 'lastName' && trimmed.isEmpty
          ? null
          : trimmed;
    }
    _profilePatch['updatedAt'] = _now().toUtc().toIso8601String();
    return _json(_profile(session));
  }

  Map<String, Object?> _sessionInfo(_Session s, {required bool current}) => {
    'id': s.id,
    'createdAt': s.createdAt.toIso8601String(),
    'lastUsedAt': null,
    'expiresAt': s.createdAt.add(sessionTtl).toIso8601String(),
    'userAgent': null,
    'ipAddress': null,
    'current': current,
  };

  static final _uuidPattern = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
    caseSensitive: false,
  );

  /// `DELETE /auth/sessions/:id`: 204 (idempotent); revoking this session
  /// also clears the refresh cookie.
  Response _revokeSession(
    Request request,
    String requestId,
    _Session current,
    String id,
  ) {
    if (!_uuidPattern.hasMatch(id)) {
      return _error(
        request,
        requestId,
        400,
        'HTTP_400',
        'Validation failed (uuid is expected)',
      );
    }
    final session = _sessions.where((s) => s.id == id).firstOrNull;
    if (session == null) {
      return _error(
        request,
        requestId,
        404,
        'AUTH_SESSION_NOT_FOUND',
        'Session not found.',
      );
    }
    session.revoked = true;
    return Response(
      204,
      headers: {if (identical(session, current)) 'set-cookie': _clearCookie()},
    );
  }

  /// `POST /auth/recovery/reset`: only the last regenerated code works;
  /// success sets the password and revokes every session.
  Future<Response> _recoveryReset(Request request, String requestId) async {
    final body = await _typedBody(
      request,
      requestId,
      valid: {
        'email': (v) => v is String && v.contains('@') && v.length <= 254
            ? null
            : 'email must be an email',
        'recoveryCode': (v) => v is String && v.isNotEmpty && v.length <= 64
            ? null
            : 'recoveryCode must be 1 to 64 characters',
        'newPassword': (v) => v is String && PasswordPolicy.check(v) == null
            ? null
            : 'newPassword is too weak',
      },
      required: const ['email', 'recoveryCode', 'newPassword'],
    );
    if (_recoveryCode == null ||
        RecoveryCodeFormat.normalize(body['recoveryCode']! as String) !=
            _recoveryCode) {
      return _error(
        request,
        requestId,
        400,
        'AUTH_RECOVERY_INVALID',
        'Nieprawidłowy e-mail lub kod odzyskiwania.',
      );
    }
    for (final s in _sessions) {
      s.revoked = true;
    }
    if (password != null) password = body['newPassword']! as String;
    return Response(204);
  }

  List<Map<String, Object?>> _schedulesOf(String deviceId) =>
      _schedules[deviceId] ??= [
        for (final row in fixtures.successCases(
          'HeatingScheduleController_list',
        ))
          if (row is List<Object?>)
            for (final item in row.whereType<Map<String, Object?>>())
              if (item['deviceId'] == deviceId) item,
      ];

  static Map<String, String? Function(Object?)> get _scheduleFields => {
    'name': (v) => v is String && HeatingScheduleRules.validName(v)
        ? null
        : 'name must be 1 to 120 characters',
    'daysOfWeek': (v) =>
        v is List<Object?> &&
            v.every((d) => d is int) &&
            HeatingScheduleRules.validDays(v.cast<int>())
        ? null
        : 'daysOfWeek must be 1 to 7 unique days 0..6',
    'startTime': (v) => v is String && HeatingScheduleRules.validTime(v)
        ? null
        : 'startTime must match HH:mm',
    'endTime': (v) => v is String && HeatingScheduleRules.validTime(v)
        ? null
        : 'endTime must match HH:mm',
    'targetTemperatureCelsius': _number('targetTemperatureCelsius', 0, 100),
    'hysteresisCelsius': _number('hysteresisCelsius', 1, 20),
    'enabled': _boolean('enabled'),
  };

  Future<Response> _createSchedule(
    Request request,
    String requestId,
    String deviceId,
  ) async {
    final device = await _mutableDevice(request, requestId, deviceId);
    final body = await _typedBody(
      request,
      requestId,
      valid: _scheduleFields,
      required: const [
        'name',
        'daysOfWeek',
        'startTime',
        'endTime',
        'targetTemperatureCelsius',
        'hysteresisCelsius',
      ],
    );
    final now = _now().toUtc().toIso8601String();
    final row = <String, Object?>{
      'id': 'cmock${(_nextScheduleId++).toString().padLeft(20, '0')}',
      'deviceId': deviceId,
      'name': body['name'],
      'daysOfWeek': body['daysOfWeek'],
      'startTime': body['startTime'],
      'endTime': body['endTime'],
      'targetTemperatureCelsius': body['targetTemperatureCelsius'],
      'hysteresisCelsius': body['hysteresisCelsius'],
      'enabled': body['enabled'] ?? true,
      'createdAt': now,
      'updatedAt': now,
    };
    _schedulesOf(deviceId).add(row);
    _reconcileSchedules(device);
    return _json(row, status: 201);
  }

  Future<Map<String, Object?>> _scheduleRow(
    Request request,
    String requestId,
    String deviceId,
    String scheduleId,
  ) async {
    final row = _schedulesOf(deviceId)
        .where((s) => s['id'] == scheduleId)
        .firstOrNull;
    if (row == null) {
      throw _Reply(
        _error(
          request,
          requestId,
          404,
          'HEATING_SCHEDULE_NOT_FOUND',
          'Heating schedule not found.',
        ),
      );
    }
    return row;
  }

  Future<Response> _updateSchedule(
    Request request,
    String requestId,
    String deviceId,
    String scheduleId,
  ) async {
    final device = await _mutableDevice(request, requestId, deviceId);
    final body = await _typedBody(request, requestId, valid: _scheduleFields);
    final row = await _scheduleRow(request, requestId, deviceId, scheduleId);
    row
      ..addAll(body)
      ..['updatedAt'] = _now().toUtc().toIso8601String();
    _reconcileSchedules(device);
    return _json(row);
  }

  Future<Response> _removeSchedule(
    Request request,
    String requestId,
    String deviceId,
    String scheduleId,
  ) async {
    final device = await _mutableDevice(request, requestId, deviceId);
    final row = await _scheduleRow(request, requestId, deviceId, scheduleId);
    _schedulesOf(deviceId).remove(row);
    _reconcileSchedules(device);
    return Response(204);
  }

  /// GI Core's reconcile with schedules on the UTC clock: suspended wins
  /// (mode OFF), else the first enabled matching schedule (by createdAt)
  /// sets target and hysteresis over the base, else the base.
  void _reconcileSchedules(Map<String, Object?> device) {
    _reconcile(device);
    final base = device['baseControlStrategy'];
    if (base is! Map<String, Object?> || device['heatingSuspended'] == true) {
      return;
    }
    final now = _now().toUtc();
    final minutes = now.hour * 60 + now.minute;
    final today = now.weekday % 7;
    final yesterday = (today + 6) % 7;
    bool matches(Map<String, Object?> s) {
      final start = HeatingScheduleRules.minutesOf('${s['startTime']}')!;
      final end = HeatingScheduleRules.minutesOf('${s['endTime']}')!;
      final days = (s['daysOfWeek']! as List<Object?>).cast<int>();
      if (start == end) return days.contains(today);
      if (start < end) {
        return days.contains(today) && minutes >= start && minutes < end;
      }
      return (days.contains(today) && minutes >= start) ||
          (days.contains(yesterday) && minutes < end);
    }

    final active = _schedulesOf('${device['id']}')
        .where((s) => s['enabled'] == true && matches(s))
        .firstOrNull;
    if (active == null) return;
    device['controlStrategy'] = {
      ...base,
      'targetTemperatureCelsius': active['targetTemperatureCelsius'],
      'hysteresisCelsius': active['hysteresisCelsius'],
    };
  }

  /// Reads a JSON body with exactly the [required] string fields.
  Future<Map<String, Object?>> _body(
    Request request,
    String requestId, {
    required List<String> required,
  }) async {
    Object? json;
    try {
      json = jsonDecode(await request.readAsString());
    } on FormatException {
      json = null;
    }
    final details = <String, List<String>>{};
    if (json is! Map<String, Object?>) {
      details['body'] = ['body must be a JSON object'];
    } else {
      for (final name in required) {
        final value = json[name];
        if (value is! String || value.isEmpty) {
          details[name] = ['$name should not be empty'];
        }
      }
      for (final name in json.keys) {
        if (!required.contains(name)) {
          details[name] = ['property $name should not exist'];
        }
      }
    }
    if (details.isNotEmpty) {
      throw _Reply(
        _error(
          request,
          requestId,
          400,
          'VALIDATION_FAILED',
          'Validation failed.',
          details: details,
        ),
      );
    }
    return json! as Map<String, Object?>;
  }

  Map<String, Object?> _identity(Map<String, Object?> user) => {
    for (final key in const ['id', 'email', 'firstName', 'lastName', 'role'])
      if (user.containsKey(key)) key: user[key],
  };

  Object? _freshen(Object? body) {
    if (!freshLastSeen) return body;
    final now = _now().toUtc().toIso8601String();
    Object? walk(Object? node) => switch (node) {
      final Map<String, Object?> map => {
        for (final MapEntry(:key, :value) in map.entries)
          key: key == 'lastSeenAt' && value != null ? now : walk(value),
      },
      final List<Object?> list => [for (final item in list) walk(item)],
      _ => node,
    };
    return walk(body);
  }

  String _issueAccess(_Session session) {
    final token = 'mock.${_hex(24)}';
    _accessTokens[token] = _Access(session, _now().add(accessTokenTtl));
    return token;
  }

  String _setCookie(String value) {
    const maxAge = Duration(days: 30);
    final expires = HttpDate.format(_now().toUtc().add(maxAge));
    return '$cookieName=$value; Max-Age=${maxAge.inSeconds}; '
        'Path=$_cookiePath; Expires=$expires; HttpOnly; SameSite=Lax';
  }

  static String? _cookie(String? header) {
    if (header == null) return null;
    for (final part in header.split(';')) {
      final eq = part.indexOf('=');
      if (eq > 0 && part.substring(0, eq).trim() == cookieName) {
        return part.substring(eq + 1).trim();
      }
    }
    return null;
  }

  /// `<uuid>.<43 base64url chars>`, the shape of Core's refresh token
  /// ([RefreshCookieCodec.valuePattern]).
  String _refreshValue() {
    final secret = base64Url
        .encode(List.generate(32, (_) => _random.nextInt(256)))
        .replaceAll('=', '');
    return '${_uuid()}.$secret';
  }

  String _uuid() {
    final bytes = List.generate(16, (_) => _random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
        '${hex.substring(20)}';
  }

  String _hex(int bytes) => [
    for (var i = 0; i < bytes; i++)
      _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ].join();

  Response _error(
    Request request,
    String requestId,
    int status,
    String code,
    String message, {
    Map<String, Object?>? details,
  }) => _json({
    'statusCode': status,
    'code': code,
    'message': message,
    'path': '/${request.url.path}',
    'requestId': requestId,
    'timestamp': _now().toUtc().toIso8601String(),
    'details': ?details,
  }, status: status);

  static Response _json(
    Object? body, {
    int status = 200,
    Map<String, String> headers = const {},
  }) => Response(
    status,
    body: jsonEncode(body),
    headers: {
      HttpHeaders.contentTypeHeader: 'application/json; charset=utf-8',
      ...headers,
    },
  );
}

final class _Pairing {
  new(this.id, this.code, this.homeId, this.name, this.roomId, this.claimedAt);

  final String id;
  final String code;
  final String homeId;
  final String name;
  final String? roomId;
  final DateTime claimedAt;
  String state = 'AWAITING_CONFIRM';
  String? failureCode;
  String? deviceId;

  bool get isOpen => state == 'AWAITING_CONFIRM' || state == 'COMPLETING';

  Map<String, Object?> view() => {
    'pairingId': id,
    'state': state,
    'deviceId': deviceId,
    'failureCode': failureCode,
    'deviceType': 'gi.boiler',
    'deviceLabel': 'GI Boiler',
    'name': name,
    'homeId': homeId,
  };
}

/// An early reply thrown out of a helper.
final class _Reply implements Exception {
  const new(this.response);

  final Response response;
}

/// [MockCore] on a real HTTP port.
final class MockCoreServer {
  new _(this._server, this.core);

  static Future<MockCoreServer> start({
    required MockCore core,
    Object host = '127.0.0.1',
    int port = 3100,
    void Function(String line)? log,
    bool testHooks = false,
  }) async {
    var handler = testHooks ? core.handlerWithTestHooks : core.handler;
    if (log != null) {
      handler = const Pipeline()
          .addMiddleware(logRequests(logger: (message, _) => log(message)))
          .addHandler(handler);
    }
    final server = await shelf_io.serve(handler, host, port);
    return MockCoreServer._(server, core);
  }

  final HttpServer _server;
  final MockCore core;

  int get port => _server.port;
  InternetAddress get address => _server.address;

  /// `http://<address>:<port>`, the base URL the app takes.
  String get baseUrl {
    final host = address.type == InternetAddressType.IPv6
        ? '[${address.address}]'
        : address.address;
    return 'http://$host:$port';
  }

  Future<void> close() => _server.close(force: true);
}
