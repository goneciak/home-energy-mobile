import 'dart:convert';
import 'dart:math' as math;

import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/demo/data/demo_homes.dart';
import 'package:gi_home/src/features/demo/data/demo_notifications.dart';
import 'package:gi_home/src/features/demo/data/demo_pairing.dart';
import 'package:gi_home/src/features/demo/data/demo_series.dart';

/// A response of [DemoCore]: status and JSON body (`null` for 204).
typedef DemoReply = ({int status, Object? body});

/// The demo appliance (plan §19.5): bundled, sanitized fixtures
/// (`assets/demo_fixtures/demo_core.json`) answered from memory, with
/// writes applied to that memory only. Pure Dart and timer-free; time
/// comes from the `now` clock.
///
/// Every device behaves as a `GI_EDGE_V1` controller, so the app's command
/// confirmation (plan §12.2) can be shown without hardware:
///
/// * `PUT .../entities/:entityId/state` writes the entity optimistically and
///   answers at once, like GI Core; the device reports it in a simulated
///   heartbeat [heartbeatDelay] later (device `lastSeenAt` and
///   `diagnostics.relayN.{output, commanded}`).
/// * `PATCH /devices/:id {"heatingSuspended"}` reconciles the effective
///   strategy (mode `OFF` while suspended, the base strategy after resuming);
///   the next heartbeat reports every switch off while suspended.
/// * `PATCH /devices/:id/control-strategy` sets the base strategy.
///
/// M3:
///
/// * Heating schedules are kept per device (CRUD with Core's 201/200/204)
///   and reconciled into `controlStrategy` like GI Core: the first enabled
///   schedule (by `createdAt`) whose window matches the UTC clock sets
///   target and hysteresis, the mode stays the base one, and a suspended
///   device is `OFF`. The reconcile also runs lazily on every request, like
///   the server's minute cron.
/// * Weather, sun, PV forecast and the PV heating plan are synthetic series
///   of [DemoSeries]; entity history is a deterministic 7-day change log.
/// * Sessions (three, one current), revoke, logout-all, recovery code
///   regeneration and reset, and the profile update act on memory.
///
/// A GI Boiler in SHADOW mode is part of the first home: its readings are
/// refreshed with every heartbeat (so they stay current) and drift a little
/// with the clock, and `GET /devices/:id/boiler/config` answers what that
/// device would confirm. Nothing about it can be written.
///
/// Any complete pairing code but [DemoPairings.wrongCode] pairs a simulated
/// GI Boiler, which confirms by itself a few seconds later ([DemoPairings]);
/// unpairing works on any device of a home the user owns.
///
/// Sessions use the mobile session mode: login and refresh answer the
/// refresh token in the body and rotate it.
///
/// Two homes: [demoHomeId], where the demo user is the owner, and
/// [demoSecondHomeId], where they may only look. Lists are narrowed by
/// `homeId`, rows of the fixtures without one belong to the first home, and
/// a write in the second home is `403 HOME_FORBIDDEN`.
///
/// Heartbeats are applied lazily when a request arrives, so nothing runs in
/// the background. Without a pending command the device still reports a
/// heartbeat every [heartbeatInterval], so it never turns stale.
final class DemoCore {
  /// [fixtures] is the decoded `demo_core.json`; it is deep-copied.
  new(
    Map<String, Object?> fixtures, {
    DateTime Function()? now,
    this.heartbeatDelay = const Duration(seconds: 3),
    this.heartbeatInterval = const Duration(seconds: 20),
    this.updateAvailable = false,
  }) : _now = now ?? DateTime.now,
       _fixtures = _copy(fixtures)! as Map<String, Object?> {
    final start = _now().toUtc();
    _historyEnd = start;
    for (final key in const ['devices', 'rooms', 'automations']) {
      for (final row in _list(key)) {
        row['homeId'] ??= demoHomeId;
      }
    }
    for (final device in _devices) {
      _lastHeartbeat[device['id']! as String] = start;
      _stampHeartbeat(device, start);
    }
    for (final row in _list('schedules')) {
      (_schedules[row['deviceId']! as String] ??= []).add(row);
    }
    _sessions.addAll(_list('sessions'));
    _reconcileAll();
  }

  /// Decodes the JSON text of `demo_core.json`.
  factory fromJsonString(
    String json, {
    DateTime Function()? now,
    Duration heartbeatDelay = const Duration(seconds: 3),
    bool updateAvailable = false,
  }) => DemoCore(
    jsonDecode(json) as Map<String, Object?>,
    now: now,
    heartbeatDelay: heartbeatDelay,
    updateAvailable: updateAvailable,
  );

  /// Access token handed out by the demo; it means nothing anywhere else.
  static const accessToken = 'demo-access-token';

  /// Refresh token of the stored demo session; a well-formed placeholder.
  static final String initialRefreshToken = _refreshTokenOf(0);

  static String _refreshTokenOf(int generation) =>
      '00000000-0000-4000-8000-000000000000.'
      '${'D' * 35}${'$generation'.padLeft(8, '0')}';

  /// The current refresh token (`null` once the session ended) and the one
  /// the last rotation replaced.
  String? _refreshToken = _refreshTokenOf(0);
  String? _previousRefreshToken;
  int _generation = 0;

  final DateTime Function() _now;
  final Map<String, Object?> _fixtures;
  final Duration heartbeatDelay;
  final Duration heartbeatInterval;

  /// Serves the `updatesStatusAvailable` fixture (a pending appliance
  /// update) instead of `updatesStatus` (nothing configured).
  final bool updateAvailable;

  final Map<String, DateTime> _lastHeartbeat = {};

  /// Device id → when its next command heartbeat is due.
  final Map<String, DateTime> _pendingHeartbeat = {};

  /// Device id → its heating schedules, oldest first.
  final Map<String, List<Map<String, Object?>>> _schedules = {};

  /// The demo user's live sessions, newest first.
  final List<Map<String, Object?>> _sessions = [];

  /// Entity id → its synthetic history (built on first use).
  final Map<String, List<Map<String, Object?>>> _history = {};
  late final DateTime _historyEnd;

  final math.Random _random = math.Random(19);
  int _nextId = 100;
  String? _recoveryCode;

  static const _apiPrefix = '/api/v1';

  /// `setup/status` of the demo appliance.
  Map<String, Object?> get setup => _fixtures['setup']! as Map<String, Object?>;

  /// The demo user (an owner).
  Map<String, Object?> get user => _fixtures['user']! as Map<String, Object?>;

  List<Map<String, Object?>> get _devices =>
      (_fixtures['devices']! as List<Object?>).cast<Map<String, Object?>>();

  /// The current `GET /devices/:id` body of [id], or `null`.
  Map<String, Object?>? deviceDetail(String id) {
    _applyHeartbeats();
    _reconcileAll();
    final device = _device(id);
    return device == null ? null : _detailOf(device);
  }

  /// Answers [method] on [path] (with the `/api/v1` prefix) with the
  /// decoded JSON [body].
  ///
  /// [query] holds the decoded query parameters.
  DemoReply handle(
    String method,
    String path,
    Object? body, {
    Map<String, String> query = const {},
  }) {
    if (!path.startsWith(_apiPrefix)) return _notFound(path);
    _applyHeartbeats();
    _reconcileAll();
    final segments = path
        .substring(_apiPrefix.length)
        .split('/')
        .where((s) => s.isNotEmpty)
        .toList();
    return switch ((method, segments)) {
      ('GET', ['health', 'live']) => _ok({'status': 'ok'}),
      ('GET', ['setup', 'status']) => _ok(setup),
      ('POST', ['auth', 'login']) => _login(),
      ('POST', ['auth', 'refresh']) => _refresh(body, path),
      ('POST', ['auth', 'logout']) => _logout(),
      ('GET', ['auth', 'me']) => _ok(user),
      ('GET', ['users', 'me', 'profile']) => _ok(_profile()),
      ('PATCH', ['users', 'me', 'profile']) => _updateProfile(body, path),
      ('POST', ['users', 'me', 'change-password']) => _changePassword(
        body,
        path,
      ),
      ('GET', ['auth', 'sessions']) => _ok(_sessions),
      ('DELETE', ['auth', 'sessions', final id]) => _revokeSession(id, path),
      ('POST', ['auth', 'logout-all']) => _logoutAll(),
      ('POST', ['auth', 'recovery', 'regenerate']) => _regenerate(),
      ('POST', ['auth', 'recovery', 'reset']) => _recoveryReset(body, path),
      ('GET', ['weather', 'current']) => _inHome(
        query,
        path,
        () => DemoSeries.weatherCurrent(_now().toUtc()),
      ),
      ('GET', ['weather', 'hourly']) => _inHome(
        query,
        path,
        () => DemoSeries.weatherHourly(_now().toUtc()),
      ),
      ('GET', ['weather', 'daily']) => _inHome(
        query,
        path,
        () => DemoSeries.weatherDaily(_now().toUtc()),
      ),
      // The demo has no provider to ask.
      ('POST', ['weather', 'refresh']) => _refreshWeather(query, path),
      ('GET', ['solar', 'current']) => _inHome(
        query,
        path,
        () => DemoSeries.solarCurrent(_now().toUtc()),
      ),
      ('GET', ['pv', 'forecast']) => _inHome(
        query,
        path,
        () => DemoSeries.pvForecast(_now().toUtc(), _peakPowerKw),
      ),
      ('GET', ['settings', 'system']) => _ok({
        'deviceName': setup['deviceName'],
        'locale': setup['locale'],
        'timezone': setup['timezone'],
      }),
      ('GET', ['appliance', 'updates', 'status']) => _ownerOnly(
        path,
        () => _ok(
          _fixtures[updateAvailable
              ? 'updatesStatusAvailable'
              : 'updatesStatus'],
        ),
      ),
      ('GET', ['homes']) => _ok(_demoHomes.homes()),
      ('PATCH', ['homes', final id]) => _homeReply(
        _demoHomes.rename(id, body),
        path,
      ),
      ('PUT', ['homes', 'devices', final id, 'home']) => _moveDevice(
        id,
        body,
        path,
      ),
      ('GET', ['homes', final id, 'members']) => _homeReply(
        _demoHomes.members(id),
        path,
      ),
      ('PUT', ['homes', final id, 'members', final userId, 'role']) =>
        _homeReply(_demoHomes.changeRole(id, userId, body), path),
      ('DELETE', ['homes', final id, 'members', final userId]) => _homeReply(
        _demoHomes.remove(id, userId),
        path,
      ),
      ('POST', ['homes', 'invitations', 'accept']) => _homeReply(
        _demoHomes.accept(body),
        path,
      ),
      ('POST', ['device-pairing']) => _ownerOnly(
        path,
        () => _claimPairing(body, path),
      ),
      ('GET', ['device-pairing', final id]) => _ownerOnly(
        path,
        () => _pairing(id, path, cancel: false),
      ),
      ('DELETE', ['device-pairing', final id]) => _ownerOnly(
        path,
        () => _pairing(id, path, cancel: true),
      ),
      ('POST', ['device-pairing', 'devices', final id, 'unpair']) => _ownerOnly(
        path,
        () => _writing(id, path, _unpair),
      ),
      ('GET', ['rooms']) => _ok(_ofHome(_rooms(), query)),
      ('POST', ['rooms']) => _ownerOnly(path, () => _createRoom(body, path)),
      ('PATCH', ['rooms', final id]) => _ownerOnly(
        path,
        () => _managing(_room(id), path, () => _updateRoom(id, body, path)),
      ),
      ('GET', ['automations']) => _ownerOnly(
        path,
        () => _ok(_ofHome(_list('automations'), query)),
      ),
      ('PATCH', ['automations', final id, 'enabled']) => _ownerOnly(
        path,
        () => _setAutomationEnabled(id, body, path),
      ),
      ('DELETE', ['automations', final id]) => _ownerOnly(
        path,
        () => _deleteAutomation(id, path),
      ),
      ('GET', ['devices']) => _deviceList(query),
      ('GET', ['devices', final id]) => _withDevice(
        id,
        path,
        (d) => _ok(_detailOf(d)),
      ),
      ('PATCH', ['devices', final id]) => _ownerOnly(
        path,
        () => _writing(id, path, (d) => _updateDevice(d, body, path)),
      ),
      ('PATCH', ['devices', final id, 'control-strategy']) => _writing(
        id,
        path,
        (d) => _updateStrategy(d, body, path),
      ),
      ('PUT', ['devices', final id, 'entities', final entityId, 'state']) =>
        _writing(id, path, (d) => _setSwitch(d, entityId, body, path)),
      ('GET', ['devices', final id, 'entities', final entityId, 'history']) =>
        _withDevice(id, path, (d) => _entityHistory(d, entityId, query, path)),
      ('GET', ['devices', final id, 'boiler', 'config']) => _withDevice(
        id,
        path,
        (d) => _ok(_boilerConfig(d)),
      ),
      ('GET', ['devices', final id, 'events']) => _withDevice(
        id,
        path,
        (d) => _events(d, query, path),
      ),
      ('GET', ['devices', final id, 'pv-heating-plan']) => _withDevice(
        id,
        path,
        (d) => _ok(_pvPlan(d)),
      ),
      ('GET', ['devices', final id, 'schedules']) => _withDevice(
        id,
        path,
        (d) => _ok(_schedulesOf(d)),
      ),
      ('POST', ['devices', final id, 'schedules']) => _writing(
        id,
        path,
        (d) => _createSchedule(d, body, path),
      ),
      ('PATCH', ['devices', final id, 'schedules', final scheduleId]) =>
        _writing(id, path, (d) => _updateSchedule(d, scheduleId, body, path)),
      ('DELETE', ['devices', final id, 'schedules', final scheduleId]) =>
        _writing(id, path, (d) => _removeSchedule(d, scheduleId, path)),
      ('POST', ['push', 'installations']) => _ok(
        _demoNotifications.registerInstallation(body, now: _now()),
      ),
      ('GET', ['push', 'installations']) => _ok(
        _demoNotifications.installations(),
      ),
      ('POST', ['push', 'installations', final installId, 'test']) =>
        switch (_demoNotifications.testInstallation(installId)) {
          final result? => _ok(result),
          null => _error(404, GiErrorCodes.pushInstallationNotFound, path),
        },
      ('DELETE', ['push', 'installations', final installId]) =>
        _demoNotifications.removeInstallation(installId)
            ? (status: 204, body: null)
            : _error(404, GiErrorCodes.pushInstallationNotFound, path),
      ('GET', ['notifications']) => _ok(_demoNotifications.list(query)),
      ('GET', ['notifications', 'unread-count']) => _ok(
        _demoNotifications.unreadCount(homeId: query['homeId']),
      ),
      ('GET', ['notifications', 'stream']) => _ok({'kind': 'keepalive'}),
      ('POST', ['notifications', 'read-all']) => _ok(
        _demoNotifications.markAllRead(homeId: query['homeId'], now: _now()),
      ),
      ('GET', ['notifications', 'preferences']) => _ok(
        _demoNotifications.preferences(),
      ),
      ('PUT', ['notifications', 'preferences']) => _ok(
        _demoNotifications.updatePreferences(body),
      ),
      ('GET', ['notifications', 'overrides']) => _ok(
        _demoNotifications.overrides(),
      ),
      ('PUT', ['notifications', 'overrides']) => _ok(
        _demoNotifications.updateOverrides(body),
      ),
      ('POST', ['notifications', final id, 'read']) =>
        _demoNotifications.setRead(id, read: true, now: _now())
            ? (status: 204, body: null)
            : _error(404, GiErrorCodes.notificationNotFound, path),
      ('POST', ['notifications', final id, 'unread']) =>
        _demoNotifications.setRead(id, read: false, now: _now())
            ? (status: 204, body: null)
            : _error(404, GiErrorCodes.notificationNotFound, path),
      ('POST', ['notifications', final id, 'dismiss']) =>
        _demoNotifications.dismiss(id, now: _now())
            ? (status: 204, body: null)
            : _error(404, GiErrorCodes.notificationNotFound, path),
      _ => _notFound(path),
    };
  }

  /// Stateful in-memory notifications and push installations for demo mode.
  late final DemoNotifications _demoNotifications = DemoNotifications(
    homeId: demoHomeId,
    deviceId: _devices.isNotEmpty
        ? _devices.first['id']! as String
        : 'demo-device',
    now: _now(),
  );

  /// The memberships of the demo homes (`GET /homes` and `/homes/...`).
  late final DemoHomes _demoHomes = DemoHomes(
    selfId: user['id']! as String,
    firstHomeId: demoHomeId,
    secondHomeId: demoSecondHomeId,
    invitedHomeId: demoInvitedHomeId,
    workshopHomeId: demoWorkshopHomeId,
  );

  /// Moves a device to another home the user owns; it leaves its room.
  DemoReply _moveDevice(String id, Object? body, String path) {
    final target = body is Map<String, Object?> ? body['homeId'] : null;
    if (target is! String || !_uuidPattern.hasMatch(target)) {
      return _error(400, 'VALIDATION_FAILED', path);
    }
    return _withDevice(id, path, (device) {
      final from = device['homeId']! as String;
      final reply = _demoHomes.move(from, target);
      if (reply.code != null || from == target) return _homeReply(reply, path);
      device
        ..['homeId'] = target
        ..['roomId'] = null
        ..['updatedAt'] = _iso(_now().toUtc());
      return _homeReply(reply, path);
    });
  }

  DemoReply _homeReply(DemoHomeReply reply, String path) =>
      switch (reply.code) {
        final String code => _error(reply.status, code, path),
        null => (status: reply.status, body: _copy(reply.body)),
      };

  /// `GET /devices/:id/events`: a deterministic journal, newest first. The
  /// GI Boiler has more entries than a first page holds; every other device
  /// has a few.
  DemoReply _events(
    Map<String, Object?> device,
    Map<String, String> query,
    String path,
  ) {
    final limit = int.tryParse(query['limit'] ?? '100');
    if (limit == null || limit < 1 || limit > 500) {
      return _error(400, 'VALIDATION_FAILED', path);
    }
    final total =
        _entities(device)
            .any((entity) => entity['sourceName'] == 'config.revision')
        ? 160
        : 12;
    final now = _now().toUtc();
    return _ok({
      'deviceId': device['id'],
      'events': [
        for (var i = 0; i < total && i < limit; i++)
          _eventAt(device['id']! as String, i, total, now),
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

  Map<String, Object?> _eventAt(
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
      'receivedAt': _iso(now.subtract(Duration(minutes: 7 + i * 23))),
    };
  }

  /// The demo home the user owns; selected when the demo starts.
  static const demoHomeId = 'd0000000-0000-4000-8000-000000000001';

  /// The demo home the user may only look at.
  static const demoSecondHomeId = 'd0000000-0000-4000-8000-000000000002';

  /// The demo home the user joins by accepting [DemoHomes.invitationToken].
  static const demoInvitedHomeId = 'd0000000-0000-4000-8000-000000000003';

  /// The demo home without devices that the user also owns, so that a device
  /// can be moved.
  static const demoWorkshopHomeId = 'd0000000-0000-4000-8000-000000000004';

  static List<Map<String, Object?>> _ofHome(
    List<Map<String, Object?>> rows,
    Map<String, String> query,
  ) => switch (query['homeId']) {
    final String id => [
      for (final row in rows)
        if (row['homeId'] == id) row,
    ],
    null => rows,
  };

  DemoReply _deviceList(Map<String, String> query) {
    final items = [
      for (final device in _ofHome(_devices, query)) _listItemOf(device),
    ];
    return _ok({
      'items': items,
      'page': 1,
      'limit': 100,
      'total': items.length,
      'totalPages': items.isEmpty ? 0 : 1,
    });
  }

  final _pairings = DemoPairings();

  /// Devices that were unpaired: they report nothing any more.
  final _unpaired = <String>{};

  DemoReply _claimPairing(Object? body, String path) {
    if (body case {
      'code': final String code,
      'name': final String name,
      'homeId': final String homeId,
    }) {
      final denied = _demoHomes.move(homeId, homeId);
      if (denied.code != null) {
        return _error(
          denied.status,
          denied.status == 404 ? 'HOME_NOT_FOUND' : denied.code!,
          path,
        );
      }
      if (code == DemoPairings.wrongCode || !isPairingCodeComplete(code)) {
        return _error(404, 'PAIRING_CODE_INVALID', path);
      }
      final existing = _pairings.byCode(code);
      if (existing != null) {
        return existing.isOpen
            ? (status: 201, body: existing.view())
            : _error(404, 'PAIRING_CODE_INVALID', path);
      }
      final roomId = body['roomId'] as String?;
      if (roomId != null && _room(roomId)?['homeId'] != homeId) {
        return _error(422, 'PAIRING_ROOM_INVALID', path);
      }
      final pairing = DemoPairing(
        _uuid(),
        code,
        homeId,
        name.trim(),
        roomId,
        _now().toUtc(),
      );
      _pairings.add(pairing);
      return (status: 201, body: pairing.view());
    }
    return _error(400, 'VALIDATION_FAILED', path);
  }

  DemoReply _pairing(String id, String path, {required bool cancel}) {
    final pairing = _pairings.byId(id);
    if (pairing == null) return _error(404, 'PAIRING_NOT_FOUND', path);
    _pairings.advance(pairing, _now().toUtc(), _addPaired);
    if (cancel && pairing.isOpen) {
      pairing
        ..state = 'CANCELLED'
        ..failureCode = 'CANCELLED_BY_OWNER';
    }
    return _ok(pairing.view());
  }

  /// The device a finished pairing adds: no entities and no report yet, and
  /// the demo never makes one up for it.
  String _addPaired(DemoPairing pairing) {
    final id = _uuid();
    final now = _now().toUtc();
    _devices.add({
      'id': id,
      'name': pairing.name,
      'description': null,
      'serialNumber': 'DEMO-$id',
      'manufacturer': 'GI Home',
      'model': 'GI Boiler',
      'firmwareVersion': null,
      'status': 'unknown',
      'type': 'GENERIC',
      'roomId': pairing.roomId,
      'homeId': pairing.homeId,
      'createdAt': _iso(now),
      'updatedAt': _iso(now),
      'lastSeenAt': null,
      'enabled': true,
      'communicationMode': 'GI_EDGE_V1',
      'lastConnectionError': null,
      'lastConnectionAttemptAt': null,
      'lastKnownIp': null,
      'hostname': null,
      'mac': null,
      'heatingRelayEntityId': null,
      'controlTemperatureEntityId': null,
      'pumpRelayEntityId': null,
      'pumpComparisonEntityId': null,
      'inverterIntegrationMode': 'DISABLED',
      'inverterVendorProfileId': null,
      'heatingSuspended': false,
      'fallbackThresholdMs': 120000,
      'boilerEstimateWindowMinutes': 10,
      'localControlTemperatureSource': 'SUPPLY',
      'dryRun': false,
      'capabilities': <Object?>[],
      'connectivityState': 'UNKNOWN',
      'diagnostics': null,
      'controlStrategy': null,
      'baseControlStrategy': null,
      'configurationVersion': 1,
      'pvHeatingConfig': null,
      'pvProductionEntityId': null,
      'pvConsumptionEntityId': null,
      'pvBoostActive': false,
      'entities': <Object?>[],
    });
    return id;
  }

  DemoReply _unpair(Map<String, Object?> device) {
    final id = device['id']! as String;
    _unpaired.add(id);
    _pendingHeartbeat.remove(id);
    device
      ..['serialNumber'] = null
      ..['status'] = 'offline'
      ..['connectivityState'] = 'OFFLINE'
      ..['communicationMode'] = 'LEGACY_ESPHOME'
      ..['updatedAt'] = _iso(_now().toUtc());
    return _ok({
      'deviceId': id,
      'unpaired': true,
      'cloudIdentityRevoked': true,
    });
  }

  /// A read about one home's surroundings; both demo homes share the series.
  DemoReply _inHome(
    Map<String, String> query,
    String path,
    Object? Function() body,
  ) {
    final id = query['homeId'];
    if (id != null &&
        id != demoHomeId &&
        id != demoSecondHomeId &&
        id != demoWorkshopHomeId) {
      return _error(404, 'HOME_NOT_FOUND', path);
    }
    return _ok(body());
  }

  /// `POST /weather/refresh`: `201`, the row is not read by the app.
  DemoReply _refreshWeather(Map<String, String> query, String path) {
    final home = _inHome(query, path, () => {'providerStatus': 'ok'});
    return home.status == 200 ? (status: 201, body: home.body) : home;
  }

  /// [handler], unless [resource] is in the home the user only looks at.
  DemoReply _managing(
    Map<String, Object?>? resource,
    String path,
    DemoReply Function() handler,
  ) => resource?['homeId'] == demoSecondHomeId
      ? _error(403, 'HOME_FORBIDDEN', path)
      : handler();

  DemoReply _writing(
    String id,
    String path,
    DemoReply Function(Map<String, Object?> device) handler,
  ) => _withDevice(
    id,
    path,
    (device) => _managing(device, path, () => handler(device)),
  );

  /// A login opens this phone's session again when logout-all ended it.
  DemoReply _login() {
    if (!_sessions.any((s) => s['current'] == true)) {
      final now = _now().toUtc();
      _sessions.insert(0, {
        'id': _uuid(),
        'createdAt': _iso(now),
        'lastUsedAt': _iso(now),
        'expiresAt': _iso(now.add(const Duration(days: 30))),
        'userAgent': 'GI Home (demo)',
        'ipAddress': null,
        'current': true,
      });
    }
    _previousRefreshToken = null;
    _refreshToken = _refreshTokenOf(++_generation);
    return _ok(_session(withUser: true));
  }

  /// `POST /auth/refresh` with `{refreshToken}`: rotates; replaying the
  /// replaced token ends the session.
  DemoReply _refresh(Object? body, String path) {
    final token = body is Map<String, Object?> ? body['refreshToken'] : null;
    if (_refreshToken == null) {
      return _error(401, 'AUTH_SESSION_REVOKED', path);
    }
    if (token == _previousRefreshToken && token != null) {
      _refreshToken = null;
      return _error(401, 'AUTH_REFRESH_TOKEN_REUSED', path);
    }
    if (token != _refreshToken) {
      return _error(401, 'AUTH_REFRESH_TOKEN_INVALID', path);
    }
    _previousRefreshToken = _refreshToken;
    _refreshToken = _refreshTokenOf(++_generation);
    return _ok(_session(withUser: false));
  }

  DemoReply _logout() {
    _refreshToken = null;
    return (status: 204, body: null);
  }

  String _uuid() {
    String hex(int n) =>
        [for (var i = 0; i < n; i++) _random.nextInt(16).toRadixString(16)]
            .join();
    return '${hex(8)}-${hex(4)}-4${hex(3)}-8${hex(3)}-${hex(12)}';
  }

  /// The demo user's profile language tag (changed by `PATCH
  /// /users/me/profile`), `null` when none is set.
  String? get profileLocale => _profile()['locale'] as String?;

  Map<String, Object?> _profile() => {
    ...user,
    ...?_fixtures['profile'] as Map<String, Object?>?,
  };

  static final _localePattern = RegExp(r'^[A-Za-z]{2,3}(-[A-Za-z0-9]{2,8})*$');

  /// `PATCH /users/me/profile`: trimmed fields; an empty last name clears
  /// it.
  DemoReply _updateProfile(Object? body, String path) {
    if (body is! Map<String, Object?>) {
      return _error(400, 'VALIDATION_FAILED', path);
    }
    final update = <String, Object?>{};
    for (final MapEntry(:key, :value) in body.entries) {
      if (value is! String) return _error(400, 'VALIDATION_FAILED', path);
      final text = value.trim();
      final valid = switch (key) {
        'firstName' => text.isNotEmpty && text.length <= 100,
        'lastName' => text.length <= 100,
        'locale' => _localePattern.hasMatch(text),
        _ => false,
      };
      if (!valid) return _error(400, 'VALIDATION_FAILED', path);
      update[key] = key == 'lastName' && text.isEmpty ? null : text;
    }
    final profile =
        (_fixtures['profile'] ??= <String, Object?>{}) as Map<String, Object?>;
    for (final MapEntry(:key, :value) in update.entries) {
      if (key == 'locale') {
        profile[key] = value;
      } else {
        user[key] = value;
      }
    }
    profile['updatedAt'] = _iso(_now().toUtc());
    return _ok(_profile());
  }

  /// `POST /users/me/change-password`: 200 `{revokedSessions}` like Core;
  /// the other sessions end, this one stays.
  DemoReply _changePassword(Object? body, String path) {
    if (body
        case {
          'currentPassword': final String current,
          'newPassword': final String next,
        }
        when body.length == 2 && current.isNotEmpty) {
      if (PasswordPolicy.check(next) != null) {
        return _error(400, 'VALIDATION_FAILED', path);
      }
      if (next == current) {
        return _error(400, 'USER_NEW_PASSWORD_SAME_AS_CURRENT', path);
      }
      final before = _sessions.length;
      _sessions.removeWhere((s) => s['current'] != true);
      return _ok({'revokedSessions': before - _sessions.length});
    }
    return _error(400, 'VALIDATION_FAILED', path);
  }

  static final _uuidPattern = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
    caseSensitive: false,
  );

  DemoReply _revokeSession(String id, String path) {
    if (!_uuidPattern.hasMatch(id)) return _error(400, 'HTTP_400', path);
    final session = _sessions.where((s) => s['id'] == id).firstOrNull;
    if (session == null) return _error(404, 'AUTH_SESSION_NOT_FOUND', path);
    _sessions.remove(session);
    return (status: 204, body: null);
  }

  DemoReply _logoutAll() {
    _sessions.clear();
    _refreshToken = null;
    return (status: 204, body: null);
  }

  DemoReply _regenerate() {
    _recoveryCode = DemoSeries.recoveryCode(_random);
    return _ok({'recoveryCode': _recoveryCode});
  }

  /// `POST /auth/recovery/reset`: only the last regenerated code of the
  /// demo user works; success ends every session.
  DemoReply _recoveryReset(Object? body, String path) {
    if (body
        case {
          'email': final String email,
          'recoveryCode': final String code,
          'newPassword': final String password,
        }
        when body.length == 3 &&
            email.contains('@') &&
            code.isNotEmpty &&
            code.length <= RecoveryCodeFormat.maxLength &&
            PasswordPolicy.check(password) == null) {
      if (email.trim().toLowerCase() != '${user['email']}'.toLowerCase() ||
          _recoveryCode == null ||
          RecoveryCodeFormat.normalize(code) != _recoveryCode) {
        return _error(400, 'AUTH_RECOVERY_INVALID', path);
      }
      _sessions.clear();
      _refreshToken = null;
      return (status: 204, body: null);
    }
    return _error(400, 'VALIDATION_FAILED', path);
  }

  Map<String, Object?> _session({required bool withUser}) => {
    'accessToken': accessToken,
    'expiresIn': 900,
    'refreshToken': _refreshToken,
    'refreshExpiresIn': const Duration(days: 30).inSeconds,
    if (withUser) 'user': user,
  };

  /// Core answers 403 to a USER on the owner/admin routes.
  DemoReply _ownerOnly(String path, DemoReply Function() handler) {
    final role = user['role'];
    if (role != 'OWNER' && role != 'ADMIN') {
      return _error(403, 'HTTP_403', path);
    }
    return handler();
  }

  /// Rooms ordered like Core: `sortOrder`, then name.
  List<Map<String, Object?>> _rooms() => _list('rooms')
    ..sort((a, b) {
      final byOrder = (a['sortOrder']! as int).compareTo(
        b['sortOrder']! as int,
      );
      return byOrder != 0
          ? byOrder
          : (a['name']! as String).compareTo(b['name']! as String);
    });

  Map<String, Object?>? _room(String id) =>
      _list('rooms').where((r) => r['id'] == id).firstOrNull;

  /// The cleaned room fields of [body], or `null` when Core would answer
  /// 400 (unknown key, bad value, or no name on create).
  Map<String, Object?>? _roomFields(
    Map<String, Object?> body, {
    required bool create,
  }) {
    const known = {'name', 'description', 'sortOrder'};
    if (body.keys.any((k) => !known.contains(k))) return null;
    if (create && body['name'] is! String) return null;
    final fields = <String, Object?>{};
    for (final MapEntry(:key, :value) in body.entries) {
      switch (key) {
        case 'name':
          if (value is! String) return null;
          final text = value.trim();
          if (text.isEmpty || text.length > 120) return null;
          fields[key] = text;
        case 'description':
          if (value == null && !create) {
            fields[key] = null;
          } else if (value is String && value.trim().length <= 500) {
            fields[key] = value.trim().isEmpty ? null : value.trim();
          } else {
            return null;
          }
        case 'sortOrder':
          if (value is! int || value < 0 || value > 10000) return null;
          fields[key] = value;
      }
    }
    return fields;
  }

  /// Room names are unique within one home.
  bool _roomNameTaken(String name, Object? homeId, {String? except}) => _list(
    'rooms',
  ).any((r) => r['name'] == name && r['id'] != except && r['homeId'] == homeId);

  /// `POST /rooms`: 201 with the new room.
  DemoReply _createRoom(Object? body, String path) {
    final requested = body is Map<String, Object?> ? body['homeId'] : null;
    if (requested == demoSecondHomeId) {
      return _error(403, 'HOME_FORBIDDEN', path);
    }
    final homeId = requested ?? demoHomeId;
    if (homeId != demoHomeId && homeId != demoWorkshopHomeId) {
      return _error(404, 'HOME_NOT_FOUND', path);
    }
    final fields = body is Map<String, Object?>
        ? _roomFields({...body}..remove('homeId'), create: true)
        : null;
    if (fields == null) return _error(400, 'VALIDATION_FAILED', path);
    final name = fields['name']! as String;
    if (_roomNameTaken(name, homeId)) {
      return _error(409, 'ROOM_NAME_EXISTS', path);
    }
    final stamp = _iso(_now().toUtc());
    final row = <String, Object?>{
      'id': _uuid(),
      'name': name,
      'description': fields['description'],
      'sortOrder': fields['sortOrder'] ?? 0,
      'createdAt': stamp,
      'updatedAt': stamp,
      'homeId': homeId,
    };
    (_fixtures['rooms']! as List<Object?>).add(row);
    return (status: 201, body: _copy(row));
  }

  /// `PATCH /rooms/:id`: 200 with the updated room.
  DemoReply _updateRoom(String id, Object? body, String path) {
    if (!_uuidPattern.hasMatch(id)) return _error(400, 'HTTP_400', path);
    final fields = body is Map<String, Object?>
        ? _roomFields(body, create: false)
        : null;
    if (fields == null) return _error(400, 'VALIDATION_FAILED', path);
    final room = _room(id);
    if (room == null) return _error(404, 'ROOM_NOT_FOUND', path);
    final name = fields['name'];
    if (name is String && _roomNameTaken(name, room['homeId'], except: id)) {
      return _error(409, 'ROOM_NAME_EXISTS', path);
    }
    room
      ..addAll(fields)
      ..['updatedAt'] = _iso(_now().toUtc());
    return _ok(room);
  }

  Map<String, Object?>? _automation(String id) =>
      _list('automations').where((r) => r['id'] == id).firstOrNull;

  /// `PATCH /automations/:id/enabled`: strictly `{enabled: bool}`; answers
  /// the updated row without `executions` and clears `lastError`.
  DemoReply _setAutomationEnabled(String id, Object? body, String path) {
    if (body is! Map<String, Object?> ||
        body.length != 1 ||
        body['enabled'] is! bool) {
      return _error(400, 'VALIDATION_FAILED', path);
    }
    final rule = _automation(id);
    if (rule == null) return _error(404, 'AUTOMATION_NOT_FOUND', path);
    rule
      ..['enabled'] = body['enabled']
      ..['lastError'] = null
      ..['updatedAt'] = _iso(_now().toUtc());
    return _ok({
      for (final MapEntry(:key, :value) in rule.entries)
        if (key != 'executions') key: value,
    });
  }

  /// `DELETE /automations/:id`: 200 `{deleted: true}`.
  DemoReply _deleteAutomation(String id, String path) {
    final rule = _automation(id);
    if (rule == null) return _error(404, 'AUTOMATION_NOT_FOUND', path);
    (_fixtures['automations']! as List<Object?>).remove(rule);
    return _ok({'deleted': true});
  }

  DemoReply _withDevice(
    String id,
    String path,
    DemoReply Function(Map<String, Object?> device) handler,
  ) {
    final device = _device(id);
    if (device == null) return _error(404, 'DEVICE_NOT_FOUND', path);
    return handler(device);
  }

  Map<String, Object?>? _device(String id) {
    for (final device in _devices) {
      if (device['id'] == id) return device;
    }
    return null;
  }

  DemoReply _updateDevice(
    Map<String, Object?> device,
    Object? body,
    String path,
  ) {
    // Core whitelists the body: only these keys, never a full device.
    if (body is! Map<String, Object?> ||
        body.isEmpty ||
        body.keys.any((k) => k != 'heatingSuspended' && k != 'roomId')) {
      return _error(400, 'VALIDATION_FAILED', path);
    }
    final suspended = body['heatingSuspended'];
    if (body.containsKey('heatingSuspended') && suspended is! bool) {
      return _error(400, 'VALIDATION_FAILED', path);
    }
    final roomId = body['roomId'];
    if (body.containsKey('roomId') && roomId != null) {
      if (roomId is! String || !_uuidPattern.hasMatch(roomId)) {
        return _error(400, 'VALIDATION_FAILED', path);
      }
      if (_room(roomId)?['homeId'] != device['homeId']) {
        return _error(404, 'ROOM_NOT_FOUND', path);
      }
    }
    final now = _now().toUtc();
    if (body.containsKey('roomId')) device['roomId'] = roomId;
    device['updatedAt'] = _iso(now);
    if (suspended is bool) {
      device['heatingSuspended'] = suspended;
      _reconcile(device);
      _scheduleHeartbeat(device, now);
    }
    return _ok(_listItemOf(device));
  }

  DemoReply _updateStrategy(
    Map<String, Object?> device,
    Object? body,
    String path,
  ) {
    if (body
        case {
          'targetTemperatureCelsius': final num target,
          'hysteresisCelsius': final num hysteresis,
          'mode': final String mode,
        }
        when target >= 0 &&
            target <= 100 &&
            hysteresis >= 1 &&
            hysteresis <= 20 &&
            const {'AUTO', 'OFF', 'MANUAL'}.contains(mode)) {
      device['baseControlStrategy'] = {
        'targetTemperatureCelsius': target,
        'hysteresisCelsius': hysteresis,
        'mode': mode,
      };
      _reconcile(device);
      _scheduleHeartbeat(device, _now().toUtc());
      return _ok({
        'controlStrategy': device['controlStrategy'],
        'baseControlStrategy': device['baseControlStrategy'],
        'configurationVersion': device['configurationVersion'],
      });
    }
    return _error(400, 'VALIDATION_FAILED', path);
  }

  DemoReply _setSwitch(
    Map<String, Object?> device,
    String entityId,
    Object? body,
    String path,
  ) {
    if (body is! Map<String, Object?> || body['state'] is! bool) {
      return _error(400, 'VALIDATION_FAILED', path);
    }
    final requested = body['state']! as bool;
    final entity = _entities(device)
        .where((e) => e['id'] == entityId)
        .firstOrNull;
    if (entity == null) return _error(404, 'DEVICE_ENTITY_NOT_FOUND', path);
    final isSwitch = entity['domain'] == 'switch';
    if (requested && isSwitch && device['heatingSuspended'] == true) {
      return _error(409, 'HEATING_SUSPENDED', path);
    }
    if (!isSwitch || entity['writable'] != true) {
      return _error(422, 'ENTITY_NOT_WRITABLE', path);
    }
    if (entity['enabled'] != true) {
      return _error(409, 'ENTITY_DISABLED', path);
    }
    final now = _now().toUtc();
    // GI_EDGE_V1, not a dry run: written optimistically, confirmed only by
    // a later heartbeat.
    entity
      ..['value'] = requested
      ..['lastSeenAt'] = _iso(now);
    _scheduleHeartbeat(device, now);
    return _ok({
      'entityId': entityId,
      'state': requested,
      'availability': entity['availability'],
      'confirmedAt': _iso(now),
    });
  }

  /// GI Core's reconcile (`heating-schedule-reconciliation.service.ts`):
  /// mode `OFF` while heating is suspended; otherwise the first enabled
  /// schedule (by `createdAt`) whose window matches now sets target and
  /// hysteresis over the base, else the base verbatim. A write bumps the
  /// version; with [onlyIfChanged] (the lazy "cron" pass) nothing is
  /// written when the strategy would not change.
  void _reconcile(Map<String, Object?> device, {bool onlyIfChanged = false}) {
    final base = device['baseControlStrategy'] as Map<String, Object?>?;
    if (base == null) return;
    final suspended = device['heatingSuspended'] == true;
    final active = suspended
        ? null
        : _schedulesOf(device)
              .where((s) => s['enabled'] == true && _matches(s))
              .firstOrNull;
    final next = <String, Object?>{
      ...base,
      if (suspended) 'mode': 'OFF',
      if (active != null) ...{
        'targetTemperatureCelsius': active['targetTemperatureCelsius'],
        'hysteresisCelsius': active['hysteresisCelsius'],
      },
    };
    final current = device['controlStrategy'] as Map<String, Object?>?;
    if (onlyIfChanged &&
        current != null &&
        next.length == current.length &&
        next.entries.every((e) => current[e.key] == e.value)) {
      return;
    }
    device
      ..['controlStrategy'] = next
      ..['configurationVersion'] = (device['configurationVersion']! as int) + 1;
  }

  void _reconcileAll() {
    for (final device in _devices) {
      _reconcile(device, onlyIfChanged: true);
    }
  }

  /// `windowMatches` of GI Core on its UTC process clock: start inclusive,
  /// end exclusive, `start == end` is the whole day, `start > end` wraps
  /// past midnight anchored on the start day. 0 = Sunday … 6 = Saturday.
  bool _matches(Map<String, Object?> schedule) {
    final now = _now().toUtc();
    final minutes = now.hour * 60 + now.minute;
    final start = HeatingScheduleRules.minutesOf('${schedule['startTime']}');
    final end = HeatingScheduleRules.minutesOf('${schedule['endTime']}');
    if (start == null || end == null) return false;
    final days = (schedule['daysOfWeek']! as List<Object?>).cast<int>();
    final today = now.weekday % 7;
    final yesterday = (today + 6) % 7;
    if (start == end) return days.contains(today);
    if (start < end) {
      return days.contains(today) && minutes >= start && minutes < end;
    }
    return (days.contains(today) && minutes >= start) ||
        (days.contains(yesterday) && minutes < end);
  }

  List<Map<String, Object?>> _list(String key) =>
      ((_fixtures[key] as List<Object?>?) ?? const [])
          .cast<Map<String, Object?>>();

  List<Map<String, Object?>> _schedulesOf(Map<String, Object?> device) =>
      _schedules[device['id']! as String] ?? const [];

  static const _scheduleKeys = {
    'name',
    'daysOfWeek',
    'startTime',
    'endTime',
    'targetTemperatureCelsius',
    'hysteresisCelsius',
    'enabled',
  };

  /// Checks a schedule body as `heating-schedule.dto.ts` does. With
  /// [create], every field but `enabled` is required.
  static bool _validSchedule(Object? body, {required bool create}) {
    if (body is! Map<String, Object?>) return false;
    if (create &&
        !_scheduleKeys.where((k) => k != 'enabled').every(body.containsKey)) {
      return false;
    }
    for (final MapEntry(:key, :value) in body.entries) {
      final ok = switch (key) {
        'name' => value is String && HeatingScheduleRules.validName(value),
        'daysOfWeek' =>
          value is List<Object?> &&
              value.every((d) => d is int) &&
              HeatingScheduleRules.validDays(value.cast<int>()),
        'startTime' ||
        'endTime' => value is String && HeatingScheduleRules.validTime(value),
        'targetTemperatureCelsius' =>
          value is num && HeatingScheduleRules.validTarget(value.toDouble()),
        'hysteresisCelsius' =>
          value is num &&
              HeatingScheduleRules.validHysteresis(value.toDouble()),
        'enabled' => value is bool,
        _ => false,
      };
      if (!ok) return false;
    }
    return true;
  }

  /// A cuid-like id (25 lowercase characters starting with `c`).
  String _cuid() => 'cdemo${(_nextId++).toRadixString(36).padLeft(20, '0')}';

  DemoReply _createSchedule(
    Map<String, Object?> device,
    Object? body,
    String path,
  ) {
    if (!_validSchedule(body, create: true)) {
      return _error(400, 'VALIDATION_FAILED', path);
    }
    final fields = _copy(body)! as Map<String, Object?>;
    final now = _iso(_now().toUtc());
    final row = <String, Object?>{
      'id': _cuid(),
      'deviceId': device['id'],
      'name': fields['name'],
      'daysOfWeek': fields['daysOfWeek'],
      'startTime': fields['startTime'],
      'endTime': fields['endTime'],
      'targetTemperatureCelsius': fields['targetTemperatureCelsius'],
      'hysteresisCelsius': fields['hysteresisCelsius'],
      'enabled': fields['enabled'] ?? true,
      'createdAt': now,
      'updatedAt': now,
    };
    (_schedules[device['id']! as String] ??= []).add(row);
    _reconcile(device);
    return (status: 201, body: _copy(row));
  }

  Map<String, Object?>? _schedule(Map<String, Object?> device, String id) =>
      _schedulesOf(device).where((s) => s['id'] == id).firstOrNull;

  DemoReply _updateSchedule(
    Map<String, Object?> device,
    String scheduleId,
    Object? body,
    String path,
  ) {
    if (!_validSchedule(body, create: false)) {
      return _error(400, 'VALIDATION_FAILED', path);
    }
    final row = _schedule(device, scheduleId);
    if (row == null) return _error(404, 'HEATING_SCHEDULE_NOT_FOUND', path);
    row
      ..addAll(_copy(body)! as Map<String, Object?>)
      ..['updatedAt'] = _iso(_now().toUtc());
    _reconcile(device);
    return _ok(row);
  }

  DemoReply _removeSchedule(
    Map<String, Object?> device,
    String scheduleId,
    String path,
  ) {
    final row = _schedule(device, scheduleId);
    if (row == null) return _error(404, 'HEATING_SCHEDULE_NOT_FOUND', path);
    _schedules[device['id']! as String]!.remove(row);
    _reconcile(device);
    return (status: 204, body: null);
  }

  double get _peakPowerKw =>
      ((_fixtures['pv'] as Map<String, Object?>?)?['peakPowerKw'] as num? ??
              6.5)
          .toDouble();

  /// `GET /devices/:id/pv-heating-plan`: FORECAST_ONLY for a device with a
  /// PV heating config, otherwise Core's defaults (DISABLED, no hours).
  Map<String, Object?> _pvPlan(Map<String, Object?> device) {
    final config = device['pvHeatingConfig'] as Map<String, Object?>?;
    final strategy =
        (device['baseControlStrategy'] ?? device['controlStrategy'])
            as Map<String, Object?>?;
    final baseTarget = strategy?['targetTemperatureCelsius'] as num? ?? 60;
    final safeMax = config?['safeMaxTemperatureCelsius'] as num? ?? 60;
    final now = _now().toUtc();
    return {
      'deviceId': device['id'],
      'generatedAt': _iso(now),
      'mode': config == null ? 'DISABLED' : 'FORECAST_ONLY',
      'safeMaxTemperatureCelsius': safeMax,
      'baseTargetCelsius': baseTarget,
      'hours': config == null
          ? const <Object?>[]
          : DemoSeries.pvPlanHours(
              now,
              peakPowerKw: _peakPowerKw,
              ratio: (config['forecastFavorableProductionRatio'] as num? ?? 0.4)
                  .toDouble(),
              baseTarget: baseTarget,
              safeMax: safeMax,
            ),
    };
  }

  static const _historyKeys = {'from', 'to', 'limit'};

  /// `GET .../entities/:entityId/history`: ascending, `from`/`to`
  /// inclusive, the OLDEST `limit` samples when truncated.
  DemoReply _entityHistory(
    Map<String, Object?> device,
    String entityId,
    Map<String, String> query,
    String path,
  ) {
    if (!query.keys.every(_historyKeys.contains)) {
      return _error(400, 'VALIDATION_FAILED', path);
    }
    var limit = 1000;
    if (query['limit'] case final text?) {
      final parsed = int.tryParse(text);
      if (parsed == null || parsed < 1 || parsed > 5000) {
        return _error(400, 'VALIDATION_FAILED', path);
      }
      limit = parsed;
    }
    final to = query.containsKey('to')
        ? DateTime.tryParse(query['to']!)
        : _now().toUtc();
    final from = query.containsKey('from')
        ? DateTime.tryParse(query['from']!)
        : to?.subtract(const Duration(hours: 24));
    if (from == null || to == null || !from.isBefore(to)) {
      return _error(400, 'HISTORY_RANGE_INVALID', path);
    }
    final entity = _entities(device)
        .where((e) => e['id'] == entityId)
        .firstOrNull;
    if (entity == null) return _error(404, 'DEVICE_ENTITY_NOT_FOUND', path);
    final all = _history[entityId] ??= DemoSeries.history(entity, _historyEnd);
    final samples = <Map<String, Object?>>[];
    for (final sample in all) {
      final at = DateTime.parse(sample['at']! as String);
      if (at.isBefore(from)) continue;
      if (at.isAfter(to) || samples.length >= limit) break;
      samples.add(sample);
    }
    return _ok({
      'entityId': entityId,
      'from': _iso(from),
      'to': _iso(to),
      'samples': samples,
    });
  }

  void _scheduleHeartbeat(Map<String, Object?> device, DateTime from) {
    _pendingHeartbeat[device['id']! as String] = from.add(heartbeatDelay);
  }

  void _applyHeartbeats() {
    final now = _now().toUtc();
    for (final device in _devices) {
      final id = device['id']! as String;
      final last = _lastHeartbeat[id];
      if (last == null || _unpaired.contains(id)) continue;
      final due = _pendingHeartbeat[id];
      if (due != null && !now.isBefore(due)) {
        _pendingHeartbeat.remove(id);
        _heartbeat(device, due);
      } else if (due == null && now.difference(last) >= heartbeatInterval) {
        _heartbeat(device, now);
      }
    }
  }

  /// What the controller reports [at]: while suspended every switch is off
  /// (GI Core sends TURN_OFF to each); the heating relay follows the
  /// thermostat on the control temperature.
  void _heartbeat(Map<String, Object?> device, DateTime at) {
    _lastHeartbeat[device['id']! as String] = at;
    final suspended = device['heatingSuspended'] == true;
    final strategy = device['controlStrategy'] as Map<String, Object?>?;
    for (final entity in _entities(device)) {
      if (entity['domain'] != 'switch') continue;
      if (suspended) {
        entity['value'] = false;
      } else if (entity['id'] == device['heatingRelayEntityId'] &&
          strategy != null) {
        entity['value'] = _thermostat(device, strategy, entity['value']);
      }
    }
    _stampHeartbeat(device, at);
  }

  bool _thermostat(
    Map<String, Object?> device,
    Map<String, Object?> strategy,
    Object? current,
  ) {
    if (strategy['mode'] == 'OFF') return false;
    final temperature = _entities(device)
        .where((e) => e['id'] == device['controlTemperatureEntityId'])
        .map((e) => e['value'])
        .whereType<num>()
        .firstOrNull;
    if (temperature == null) return false;
    final target = strategy['targetTemperatureCelsius']! as num;
    final hysteresis = strategy['hysteresisCelsius']! as num;
    if (temperature >= target) return false;
    if (temperature < target - hysteresis) return true;
    return current == true;
  }

  void _stampHeartbeat(Map<String, Object?> device, DateTime at) {
    device['lastSeenAt'] = _iso(at);
    if (_isShadowBoiler(device)) {
      _stampShadowBoiler(device, at);
      return;
    }
    final diagnostics = device['diagnostics'] as Map<String, Object?>?;
    if (diagnostics == null) return;
    var heating = false;
    for (final entity in _entities(device)) {
      final relay = RegExp(r'^relay_?(\d+)$')
          .firstMatch('${entity['sourceName']}');
      if (entity['domain'] != 'switch' || relay == null) continue;
      final on = entity['value'] == true;
      diagnostics['relay${relay.group(1)}'] = {'output': on, 'commanded': on};
      entity['lastSeenAt'] = _iso(at);
      if (entity['id'] == device['heatingRelayEntityId']) heating = on;
    }
    if (device['heatingRelayEntityId'] != null) {
      diagnostics['currentState'] = heating ? 'HEATING' : 'IDLE';
    }
  }

  static bool _isShadowBoiler(Map<String, Object?> device) =>
      _entities(device).any((e) => e['sourceName'] == 'device.mode');

  /// A GI Boiler reports every reading with each heartbeat; the temperatures
  /// swing a little around their base values with the clock, so the screen
  /// is not frozen. The commands and the mode never change.
  void _stampShadowBoiler(Map<String, Object?> device, DateTime at) {
    final seconds = at.difference(_historyEnd).inSeconds;
    double swing(double base, double amplitude, double period) =>
        ((base + amplitude * math.sin(seconds / period)) * 10).round() / 10;
    const bases = {
      'boiler.temp_boiler': (62.5, 1.5, 90.0),
      'boiler.temp_return': (48.0, 1.0, 120.0),
      'boiler.temp_valve': (45.5, 1.0, 150.0),
      'boiler.temp_dhw': (51.0, 0.5, 200.0),
      'boiler.temp_room': (21.5, 0.2, 300.0),
      'boiler.temp_outdoor': (4.5, 0.2, 400.0),
    };
    for (final entity in _entities(device)) {
      entity['lastSeenAt'] = _iso(at);
      final base = bases['${entity['sourceName']}'];
      if (base != null) {
        entity['value'] = swing(base.$1, base.$2, base.$3);
      }
    }
  }

  /// `GET /devices/:id/boiler/config`: what the device confirms, built from
  /// its entities like Core builds it. Any device answers; one without
  /// `config.revision` is `supported: false`.
  Map<String, Object?> _boilerConfig(Map<String, Object?> device) {
    final now = _iso(_now().toUtc());
    final byKey = {
      for (final entity in _entities(device)) '${entity['sourceName']}': entity,
    };
    Object? value(String key) => byKey[key]?['value'];
    final supported = byKey.containsKey('config.revision');
    return {
      'deviceId': device['id'],
      'homeId': device['homeId'],
      'supported': supported,
      'mode': 'SHADOW',
      'notice':
          'TRYB OBSERWACJI — kotłem steruje dotychczasowy sterownik. '
          'Zmiany nastaw wpływają wyłącznie na symulowane decyzje regulatora.',
      'revision': value('config.revision'),
      'syncedAt': supported ? now : null,
      'deviceOnline': supported,
      'strategy': {
        'active': null,
        'requested': null,
        'available': <Object?>[
          {
            'id': 'WEATHER_CURVE',
            'weatherMode': 0,
            'label': 'Krzywa grzewcza (pogodowa)',
            'description':
                'Temperatura zasilania wyliczana z temperatury zewnętrznej, '
                'z ograniczoną korektą pokojową i ograniczonym '
                'wyprzedzaniem wg prognozy.',
            'requires': <Object?>[
              'curveSlope',
              'curveExponent',
              'minSupply',
              'maxSupply',
            ],
          },
          {
            'id': 'FIXED_SUPPLY',
            'weatherMode': 1,
            'label': 'Stała temperatura zasilania',
            'description':
                'Regulator utrzymuje stałą temperaturę zasilania '
                'niezależnie od pogody.',
            'requires': <Object?>['supplyManual'],
          },
        ],
      },
      'fields': [
        if (supported)
          {
            'key': 'roomSetpoint',
            'label': 'Temperatura zadana pomieszczenia',
            'group': 'SETPOINTS',
            'tier': 'USER',
            'unit': 'C',
            'min': 5,
            'max': 30,
            'step': 0.5,
            'description': 'Temperatura, do której dąży regulator pogodowy.',
            'applied': 22.0,
            'appliedAt': now,
            'requested': null,
            'status': 'IN_SYNC',
            'rejectReason': null,
            'writable': false,
          },
      ],
      'notRemote': {
        'SERVICE': <Object?>[
          'coPumpOn',
          'coPumpHysteresis',
          'dhwHysteresis',
          'dhwMaxPriority',
          'coBreakAfterPriority',
          'dhwCoolingGuard',
          'pumpsWhenBoilerOff',
          'noDhwSensor',
        ],
        'LOCAL_ONLY': <Object?>[
          'regulation',
          'pid*',
          'combustionProfile',
          'feed*',
          'fan*',
          'sustain*',
          'minPower',
          'maxPower',
          'minSetpoint',
          'maxSetpoint',
          'minReturn',
          'returnHysteresis',
          'valve*',
          'outputs',
          'mode(ACTIVE)',
        ],
      },
      'diagnostics': {
        if (supported) ...{'supervisor_level': value('diag.supervisor_level')},
        if (supported) 'armed': false,
      },
      'weather': {
        'forecastState': supported ? 'ok' : null,
        'forecastWeight': supported ? 0.6 : null,
        'forecastOutdoorC': value('weather.forecast_outdoor'),
        'measuredOutdoorC': null,
        'predictedOutdoorC': value('weather.forecast_outdoor'),
        'hypotheticalSupplyTargetC': value('shadow.weather_supply_target'),
        'decisionReason': supported ? 'heating-curve' : null,
        'sentToDevice': null,
      },
    };
  }

  static List<Map<String, Object?>> _entities(Map<String, Object?> device) =>
      (device['entities']! as List<Object?>).cast<Map<String, Object?>>();

  static const _detailOnly = {
    'baseControlStrategy',
    'configurationVersion',
    'controlStrategy',
    'diagnostics',
    'entities',
    'hostname',
    'mac',
    'pvBoostActive',
    'pvConsumptionEntityId',
    'pvHeatingConfig',
    'pvProductionEntityId',
  };

  static const _listOnly = {
    'capabilities',
    'createdAt',
    'serialNumber',
    'type',
    'updatedAt',
  };

  Map<String, Object?> _detailOf(Map<String, Object?> device) =>
      _copy({
            for (final MapEntry(:key, :value) in device.entries)
              if (!_listOnly.contains(key)) key: value,
          })!
          as Map<String, Object?>;

  /// The list-item shape (also the `PATCH /devices/:id` answer): status in
  /// upper case, with the fault count and state from the diagnostics.
  Map<String, Object?> _listItemOf(Map<String, Object?> device) {
    final diagnostics = device['diagnostics'] as Map<String, Object?>?;
    return _copy({
          for (final MapEntry(:key, :value) in device.entries)
            if (!_detailOnly.contains(key)) key: value,
          'status': '${device['status']}'.toUpperCase(),
          'activeFaultCount':
              (diagnostics?['activeFaults'] as List<Object?>?)?.length ?? 0,
          'currentState': diagnostics?['currentState'],
        })!
        as Map<String, Object?>;
  }

  static DemoReply _ok(Object? body) => (status: 200, body: _copy(body));

  DemoReply _error(int status, String code, String path) => (
    status: status,
    body: {
      'statusCode': status,
      'code': code,
      'message': code,
      'path': path,
      'requestId': 'demo',
      'timestamp': _iso(_now().toUtc()),
    },
  );

  DemoReply _notFound(String path) => _error(404, 'HTTP_404', path);

  static String _iso(DateTime time) => time.toUtc().toIso8601String();

  static Object? _copy(Object? value) => switch (value) {
    final Map<String, Object?> map => <String, Object?>{
      for (final MapEntry(:key, value: v) in map.entries) key: _copy(v),
    },
    final List<Object?> list => [for (final v in list) _copy(v)],
    _ => value,
  };
}
