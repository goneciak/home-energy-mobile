import 'dart:async';

import 'package:dio/dio.dart';

import 'package:gi_core_api/src/auth/auth_session_manager.dart';
import 'package:gi_core_api/src/auth/auth_state.dart';
import 'package:gi_core_api/src/auth/monotonic_clock.dart';
import 'package:gi_core_api/src/auth/token_vault.dart';
import 'package:gi_core_api/src/catalog/endpoint.dart';
import 'package:gi_core_api/src/catalog/endpoints.dart';
import 'package:gi_core_api/src/converters/json_converters.dart';
import 'package:gi_core_api/src/failures/api_failure.dart';
import 'package:gi_core_api/src/failures/error_codes.dart';
import 'package:gi_core_api/src/failures/failure_mapping.dart';
import 'package:gi_core_api/src/failures/failure_observer.dart';
import 'package:gi_core_api/src/http/client_info.dart';
import 'package:gi_core_api/src/http/concurrency_limiter.dart';
import 'package:gi_core_api/src/http/conditional_get.dart';
import 'package:gi_core_api/src/http/dio_factory.dart';
import 'package:gi_core_api/src/http/interceptors.dart';
import 'package:gi_core_api/src/http/response_decoding.dart';
import 'package:gi_core_api/src/models/account_models.dart';
import 'package:gi_core_api/src/models/auth_models.dart';
import 'package:gi_core_api/src/models/automation.dart';
import 'package:gi_core_api/src/models/boiler_config.dart';
import 'package:gi_core_api/src/models/device_commands.dart';
import 'package:gi_core_api/src/models/device_detail.dart';
import 'package:gi_core_api/src/models/device_events.dart';
import 'package:gi_core_api/src/models/device_list_item.dart';
import 'package:gi_core_api/src/models/device_pairing.dart';
import 'package:gi_core_api/src/models/enums.dart';
import 'package:gi_core_api/src/models/environment_models.dart';
import 'package:gi_core_api/src/models/heating_schedule.dart';
import 'package:gi_core_api/src/models/history.dart';
import 'package:gi_core_api/src/models/home.dart';
import 'package:gi_core_api/src/models/home_members.dart';
import 'package:gi_core_api/src/models/notification_models.dart';
import 'package:gi_core_api/src/models/push_models.dart';
import 'package:gi_core_api/src/models/room.dart';
import 'package:gi_core_api/src/models/system_models.dart';
import 'package:gi_core_api/src/models/user_models.dart';
import 'package:gi_core_api/src/probe/appliance_address.dart';
import 'package:gi_core_api/src/probe/home_support.dart';
import 'package:gi_core_api/src/remote/remote_gateway_adapter.dart';

/// Delay before automatic retry number [attempt] (0-based).
typedef RetryBackoff = Duration Function(int attempt);

/// Typed client for the MVP subset of the GI Core API (`/api/v1`).
///
/// Every method throws [ApiFailure] and nothing else. Idempotent reads are
/// retried up to their catalog limit after transient failures; writes never
/// are, apart from the single replay after a 401 refresh.
///
/// At most [ConcurrencyLimiter.perApplianceRequests] requests of one client
/// (session calls included) are on the wire at once (plan §11); the rest
/// queue in arrival order.
///
/// Homes: [discoverHomes] (or [homes]) finds out whether this GI Core has
/// them. A `homeId` is always passed by the caller, per call; it is accepted
/// only while [homeSupport] is [HomeSupport.supported] and otherwise the call
/// fails with an [ArgumentError] before anything is sent. Reads of home data
/// take a [CancelToken] so that switching the home can abandon them (they then
/// fail with [CancelledFailure]); writes cannot be cancelled and are never
/// retried.
final class GiCoreClient {
  new _(
    this._dio,
    this._sessionDio,
    this.session,
    this.requestLimiter,
    this._backoff,
    this._onFailure,
    this._decodeMode,
  ) {
    // The next session may meet a different GI Core version.
    session.states.listen((state) {
      if (state is AuthUnauthenticated || state is AuthSessionLost) {
        _homeSupport = HomeSupport.unknown;
      }
    });
  }

  /// Wires the session manager (own raw Dio) and the API Dio (with auth
  /// interceptor) for [address]. [onFailure] sees every [ApiFailure] a
  /// public call throws (local diagnostics).
  ///
  /// [expectedInitializedAt] and [expectedDeviceName] are the fingerprint of
  /// the stored session; [onApplianceRenamed] hears about a new device name
  /// (see [AuthSessionManager.new]).
  ///
  /// [requestLimiter] caps the requests in flight to the appliance (default:
  /// a new limiter of [ConcurrencyLimiter.perApplianceRequests]); share one
  /// only between clients of the same appliance. [localNetworkDenied]
  /// recognises a denied local-network permission. [decodeMode] defaults to
  /// [DecodeMode.tolerant]; contract tests pass [DecodeMode.strict] or
  /// [DecodeMode.fromEnvironment].
  ///
  /// With [etagCache], `GET /devices` and `GET /devices/:id` are sent as
  /// conditional GETs (plan §6.5 pt 4, spike S4). Entries are keyed by
  /// [etagScope] (e.g. the profile id) and the signed-in user, and the cache
  /// is cleared whenever the session stops being authenticated (logout,
  /// logout-all, revoked or expired session).
  ///
  /// [httpClientAdapter], [clock], [now] and [retryBackoff] exist for tests.
  factory create({
    required ApplianceAddress address,
    required TokenVault vault,
    required ClientInfo clientInfo,
    String Function()? acceptLanguage,
    HttpLogSink? log,
    DateTime? expectedInitializedAt,
    String? expectedDeviceName,
    ApplianceRenamed? onApplianceRenamed,
    Future<void> Function()? waitUntilForeground,
    ApiFailureObserver? onFailure,
    ConcurrencyLimiter? requestLimiter,
    LocalNetworkDeniedDetector localNetworkDenied =
        defaultLocalNetworkDeniedDetector,
    DecodeMode decodeMode = DecodeMode.tolerant,
    HttpClientAdapter? httpClientAdapter,
    MonotonicClock? clock,
    DateTime Function()? now,
    RetryBackoff? retryBackoff,
    EtagCache? etagCache,
    String etagScope = '',
  }) {
    final limiter =
        requestLimiter ??
        ConcurrencyLimiter(ConcurrencyLimiter.perApplianceRequests);
    Dio build({
      HttpClientAdapter? adapter,
      AuthInterceptor? auth,
      ConditionalGetInterceptor? conditionalGet,
    }) => createCoreDio(
      apiBaseUrl: address.apiBaseUrl,
      clientInfo: clientInfo,
      acceptLanguage: acceptLanguage,
      auth: auth,
      conditionalGet: conditionalGet,
      log: log,
      httpClientAdapter: adapter,
      limiter: limiter,
      localNetworkDenied: localNetworkDenied,
    );
    // Closing a Dio closes its adapter, and the session Dio is closed later
    // than the other one (see [close]): a gateway adapter is not shared.
    final sessionDio = build(
      adapter: switch (httpClientAdapter) {
        final RemoteGatewayAdapter gateway => gateway.fork(),
        _ => httpClientAdapter,
      },
    );
    final session = AuthSessionManager(
      dio: sessionDio,
      vault: vault,
      clock: clock,
      now: now,
      expectedInitializedAt: expectedInitializedAt,
      expectedDeviceName: expectedDeviceName,
      onApplianceRenamed: onApplianceRenamed,
      waitUntilForeground: waitUntilForeground,
      decodeMode: decodeMode,
    );
    final conditionalGet = etagCache == null
        ? null
        : ConditionalGetInterceptor(
            etagCache,
            scope: () => switch (session.state) {
              AuthAuthenticated(:final user) => '$etagScope/${user.id}',
              _ => null,
            },
          );
    if (etagCache != null) {
      session.states.listen((state) {
        if (state is! AuthAuthenticated) etagCache.clear();
      });
    }
    return GiCoreClient._(
      build(
        adapter: httpClientAdapter,
        auth: AuthInterceptor(session),
        conditionalGet: conditionalGet,
      ),
      sessionDio,
      session,
      limiter,
      retryBackoff ?? _defaultBackoff,
      onFailure,
      decodeMode,
    ).._etagCache = etagCache;
  }

  EtagCache? _etagCache;

  /// Forgets the responses kept for conditional GETs, e.g. when the user
  /// leaves a home; the next reads get full responses.
  void clearResponseCache() => _etagCache?.clear();

  final Dio _dio;
  final Dio _sessionDio;
  final RetryBackoff _backoff;
  final ApiFailureObserver? _onFailure;
  final DecodeMode _decodeMode;
  Future<void>? _userReload;
  HomeSupport _homeSupport = HomeSupport.unknown;
  final _homeAccessChanges = StreamController<HomeAccessChange>.broadcast();

  /// Whether this GI Core has homes, as last proven by [homes] or
  /// [discoverHomes]; unknown again after the session ends.
  HomeSupport get homeSupport => _homeSupport;

  /// Calls refused with `HOME_FORBIDDEN` or `HOME_NOT_FOUND`: listen to read
  /// the homes again.
  Stream<HomeAccessChange> get homeAccessChanges => _homeAccessChanges.stream;

  /// Session owner; expose [AuthSessionManager.states] to the UI.
  final AuthSessionManager session;

  /// The per-appliance cap shared by every request of this client.
  final ConcurrencyLimiter requestLimiter;

  Future<HealthLive> healthLive() => _call(
    GiEndpoints.healthLive,
    (json) => HealthLive.fromJson(asJsonObject(json)),
    (health) => health.toJson(),
  );

  Future<SetupStatus> setupStatus() => _call(
    GiEndpoints.setupStatus,
    (json) => SetupStatus.fromJson(asJsonObject(json)),
    (status) => status.toJson(),
  );

  /// See [AuthSessionManager.restore].
  Future<AuthState> restoreSession() =>
      observeFailures(_onFailure, session.restore);

  /// See [AuthSessionManager.login].
  Future<CurrentUser> login({
    required String email,
    required String password,
  }) => observeFailures(
    _onFailure,
    () => session.login(email: email, password: password),
  );

  /// See [AuthSessionManager.logout].
  Future<LogoutResult> logout() => session.logout();

  /// `GET /auth/me`; also refreshes the user held by the session state.
  Future<CurrentUser> me() async {
    final user = await _call(
      GiEndpoints.authMe,
      (json) => CurrentUser.fromJson(asJsonObject(json)),
      (user) => user.toJson(),
    );
    session.updateUser(user);
    return user;
  }

  Future<UserProfile> profile() => _call(
    GiEndpoints.usersMeProfile,
    (json) => UserProfile.fromJson(asJsonObject(json)),
    (profile) => profile.toJson(),
  );

  Future<ChangePasswordResult> changePassword(ChangePasswordRequest request) =>
      _call(
        GiEndpoints.usersMeChangePassword,
        (json) => ChangePasswordResult.fromJson(asJsonObject(json)),
        (result) => result.toJson(),
        data: request.toJson(),
      );

  /// `PATCH /users/me/profile`: only the fields set in [update] are sent;
  /// the session's user picks up the new names. An update that breaks the
  /// DTO rules throws [ArgumentError] before anything is sent.
  Future<UserProfile> updateProfile(ProfileUpdate update) async {
    final problems = update.validate();
    if (problems.isNotEmpty) {
      throw ArgumentError.value(
        problems.map((p) => p.name).join(', '),
        'update',
        'breaks the server rules',
      );
    }
    final profile = await _call(
      GiEndpoints.usersMeProfileUpdate,
      (json) => UserProfile.fromJson(asJsonObject(json)),
      (profile) => profile.toJson(),
      data: update.toJson(),
    );
    if (session.state case AuthAuthenticated(:final user)
        when user.id == profile.id) {
      session.updateUser(
        user.copyWith(
          firstName: profile.firstName,
          lastName: profile.lastName,
          mustChangePassword: profile.mustChangePassword,
        ),
      );
    }
    return profile;
  }

  /// `GET /auth/sessions`: live sessions of the user, newest first.
  Future<List<AuthSessionInfo>> authSessions() => _call(
    GiEndpoints.authSessionsList,
    (json) => [
      for (final row in asJsonList(json))
        AuthSessionInfo.fromJson(asJsonObject(row)),
    ],
    (rows) => [for (final row in rows) row.toJson()],
  );

  /// `DELETE /auth/sessions/:sessionId`: 204, idempotent. Pass [current]
  /// when [sessionId] is this phone's session (`AuthSessionInfo.current`):
  /// the server then revokes the access token at once, so the session ends
  /// locally too. Never retried automatically.
  Future<void> revokeSession(String sessionId, {bool current = false}) async {
    await _call<void>(
      GiEndpoints.authSessionRevoke,
      (_) {},
      (_) => null,
      pathParams: {'sessionId': sessionId},
      noContent: true,
    );
    if (current) await session.endLocally();
  }

  /// `POST /auth/logout-all`: 204; every session of the user is revoked,
  /// this one included, so the session ends locally (callers also drop
  /// per-user caches). On a failure nothing local changes. Never retried
  /// automatically.
  Future<void> logoutAll() async {
    await _call<void>(
      GiEndpoints.authLogoutAll,
      (_) {},
      (_) => null,
      noContent: true,
    );
    await session.endLocally();
  }

  /// `POST /auth/recovery/regenerate`: a new recovery code, shown once; the
  /// previous one stops working. Sessions are not affected. Never logged.
  Future<RecoveryCodeResult> regenerateRecoveryCode() => _call(
    GiEndpoints.authRecoveryRegenerate,
    (json) => RecoveryCodeResult.fromJson(asJsonObject(json)),
    (result) => result.toJson(),
  );

  /// `POST /auth/recovery/reset` (public): 204. Every session of the user is
  /// revoked; the recovery code stays valid, so callers should push a
  /// regeneration after the next login. 400 `AUTH_RECOVERY_INVALID` for a
  /// wrong e-mail or code, [RateLimitedFailure] after 5 requests in 15
  /// minutes. A request that breaks the DTO rules throws [ArgumentError]
  /// before anything is sent.
  Future<void> resetPasswordWithRecoveryCode(
    RecoveryResetRequest request,
  ) async {
    final problems = request.validate();
    if (problems.isNotEmpty) {
      throw ArgumentError.value(
        problems.map((p) => p.name).join(', '),
        'request',
        'breaks the server rules',
      );
    }
    // The code and the password only go to the saved appliance.
    await observeFailures(_onFailure, session.verifyAppliance);
    return await _call<void>(
      GiEndpoints.authRecoveryReset,
      (_) {},
      (_) => null,
      data: request.toJson(),
      noContent: true,
    );
  }

  /// `GET /homes`: the homes the user can access, sorted by name. On a GI
  /// Core without homes this throws [RouteAbsentFailure]. Either answer
  /// updates [homeSupport]; other failures leave it as it was.
  Future<List<HomeSummary>> homes({CancelToken? cancelToken}) async {
    try {
      final homes = await _call(
        GiEndpoints.homesList,
        (json) => [
          for (final home in asJsonList(json))
            HomeSummary.fromJson(asJsonObject(home)),
        ],
        (homes) => [for (final home in homes) home.toJson()],
        cancelToken: cancelToken,
      );
      _homeSupport = classifyHomeSupport(null);
      return homes;
    } on RouteAbsentFailure catch (failure) {
      _homeSupport = classifyHomeSupport(failure);
      rethrow;
    }
  }

  /// [homes] as a verdict instead of an exception.
  Future<HomeDiscovery> discoverHomes({CancelToken? cancelToken}) async {
    try {
      final found = await homes(cancelToken: cancelToken);
      return HomeDiscovery(HomeSupport.supported, homes: found);
    } on ApiFailure catch (failure) {
      final support = classifyHomeSupport(failure);
      return HomeDiscovery(
        support,
        failure: support == HomeSupport.unknown ? failure : null,
      );
    }
  }

  /// `GET /rooms`; [homeId] narrows it to one home.
  Future<List<Room>> rooms({String? homeId, CancelToken? cancelToken}) => _call(
    GiEndpoints.roomsList,
    (json) => [
      for (final room in asJsonList(json)) Room.fromJson(asJsonObject(room)),
    ],
    (rooms) => [for (final room in rooms) room.toJson()],
    query: _homeQuery(homeId),
    cancelToken: cancelToken,
  );

  /// `GET /devices?page=&limit=`; [limit] is capped at 100 by the server.
  /// [homeId] narrows the list to one home.
  Future<ListPage<DeviceListItem>> devices({
    int page = 1,
    int limit = 100,
    String? homeId,
    CancelToken? cancelToken,
  }) => _call(
    GiEndpoints.devicesList,
    (json) => ListPage.fromJson(
      asJsonObject(json),
      (item) => DeviceListItem.fromJson(asJsonObject(item)),
    ),
    (list) => list.toJson((item) => item.toJson()),
    query: {'page': page, 'limit': limit, ...?_homeQuery(homeId)},
    cancelToken: cancelToken,
  );

  Future<DeviceDetail> device(String id, {CancelToken? cancelToken}) => _call(
    GiEndpoints.devicesDetail,
    (json) => DeviceDetail.fromJson(asJsonObject(json)),
    (device) => device.toJson(),
    pathParams: {'id': id},
    cancelToken: cancelToken,
  );

  /// `GET /settings/system` (OWNER, ADMIN, SERVICE).
  Future<SystemSettings> systemSettings() => _call(
    GiEndpoints.settingsSystem,
    (json) => SystemSettings.fromJson(asJsonObject(json)),
    (settings) => settings.toJson(),
  );

  /// `GET /appliance/updates/status` (OWNER, ADMIN).
  Future<ApplianceUpdateStatus> applianceUpdateStatus() => _call(
    GiEndpoints.applianceUpdatesStatus,
    (json) => ApplianceUpdateStatus.fromJson(asJsonObject(json)),
    (status) => status.toJson(),
  );

  /// `PUT /devices/:deviceId/entities/:entityId/state` with exactly
  /// `{"state": state}` (OWNER, ADMIN; plan §12.2).
  ///
  /// The returned [SwitchCommandResult.state] is NOT the new state of the
  /// switch: a GI Edge device in dry-run returns its OLD value, a GI Edge
  /// device otherwise echoes the request before the controller acted, and
  /// the response never states the communication mode or the outcome. The
  /// caller must re-read the device and confirm the command its own way.
  ///
  /// Never retried automatically (only the single replay after a 401
  /// refresh): repeating a switch command is the user's decision.
  Future<SwitchCommandResult> setSwitchState(
    String deviceId,
    String entityId, {
    required bool state,
  }) => _call(
    GiEndpoints.setSwitchState,
    (json) => SwitchCommandResult.fromJson(asJsonObject(json)),
    (result) => result.toJson(),
    pathParams: {'id': deviceId, 'entityId': entityId},
    data: {'state': state},
  );

  /// `PATCH /devices/:deviceId` with ONLY `{"heatingSuspended": suspended}`
  /// (OWNER, ADMIN; plan §12.1). Returns the list-item shape
  /// (`DeviceResponseDto`: UPPERCASE status, `currentState`,
  /// `activeFaultCount`), not the details shape.
  ///
  /// The server turns the relays off and rewrites the effective strategy
  /// asynchronously after answering; confirm by re-reading the device.
  /// Never retried automatically.
  Future<DeviceListItem> setHeatingSuspended(
    String deviceId, {
    required bool suspended,
  }) => _call(
    GiEndpoints.updateDevice,
    (json) => DeviceListItem.fromJson(asJsonObject(json)),
    (device) => device.toJson(),
    pathParams: {'id': deviceId},
    data: {'heatingSuspended': suspended},
  );

  /// `GET /automations` (OWNER, ADMIN): a plain array, no pagination. Never
  /// call it for a USER account (403). [homeId] narrows it to one home.
  Future<List<Automation>> automations({
    String? homeId,
    CancelToken? cancelToken,
  }) => _call(
    GiEndpoints.automationsList,
    (json) => [
      for (final row in asJsonList(json))
        Automation.fromJson(asJsonObject(row)),
    ],
    (rows) => [for (final row in rows) row.toJson()],
    query: _homeQuery(homeId),
    cancelToken: cancelToken,
  );

  /// `PATCH /automations/:id/enabled` with exactly `{"enabled": enabled}`
  /// (OWNER, ADMIN). The answer is the authoritative updated rule (without
  /// its executions). Enabling a rule can switch heating relays later; the
  /// caller confirms that with the user first. Never retried automatically.
  Future<Automation> setAutomationEnabled(String id, {required bool enabled}) =>
      _call(
        GiEndpoints.automationsSetEnabled,
        (json) => Automation.fromJson(asJsonObject(json)),
        (rule) => rule.toJson(),
        pathParams: {'id': id},
        data: {'enabled': enabled},
      );

  /// `DELETE /automations/:id` (OWNER, ADMIN): answers 200
  /// `{"deleted": true}`; anything else is an unexpected shape. Irreversible
  /// and never retried automatically.
  Future<void> deleteAutomation(String id) => _call<void>(
    GiEndpoints.automationsDelete,
    (json) {
      final result = AutomationDeleteResult.fromJson(asJsonObject(json));
      if (!result.deleted) {
        throw const FormatException('the server did not confirm the delete');
      }
    },
    (_) => null,
    pathParams: {'id': id},
  );

  /// `POST /rooms` (OWNER, ADMIN): 201 with the new room. Only the keys that
  /// are set are sent. [name] is trimmed and must be 1-120 characters,
  /// [description] at most 500 and [sortOrder] 0-10000, otherwise an
  /// [ArgumentError] is thrown before anything is sent. A name that is taken
  /// answers 409 `ROOM_NAME_EXISTS`. [homeId] names the home that gets the
  /// room. Never retried automatically.
  Future<Room> createRoom(
    String name, {
    String? description,
    int? sortOrder,
    String? homeId,
  }) {
    final body = {
      ..._roomRequestBody(
        name: name,
        description: description,
        sortOrder: sortOrder,
      ),
      'homeId': ?_checkedHomeId(homeId),
    };
    return _call(
      GiEndpoints.roomsCreate,
      (json) => Room.fromJson(asJsonObject(json)),
      (room) => room.toJson(),
      data: body,
    );
  }

  /// `PATCH /rooms/:id` (OWNER, ADMIN): sends only the keys that are given.
  /// [clearDescription] sends `"description": null`; it excludes
  /// [description]. Never retried automatically.
  Future<Room> updateRoom(
    String id, {
    String? name,
    String? description,
    bool clearDescription = false,
    int? sortOrder,
  }) {
    if (clearDescription && description != null) {
      throw ArgumentError('description and clearDescription are exclusive');
    }
    final body = _roomRequestBody(
      name: name,
      description: description,
      clearDescription: clearDescription,
      sortOrder: sortOrder,
    );
    return _call(
      GiEndpoints.roomsUpdate,
      (json) => Room.fromJson(asJsonObject(json)),
      (room) => room.toJson(),
      pathParams: {'id': id},
      data: body,
    );
  }

  /// `PATCH /devices/:deviceId` with ONLY `{"roomId": roomId}` (OWNER,
  /// ADMIN); a `null` [roomId] unassigns the device. The body is built by
  /// hand on purpose: the server rejects every other key it does not
  /// whitelist (400 `VALIDATION_FAILED`) and accepts many that must never
  /// be sent from here. Returns the list-item shape. Never retried
  /// automatically.
  Future<DeviceListItem> setDeviceRoom(String deviceId, String? roomId) =>
      _call(
        GiEndpoints.updateDevice,
        (json) => DeviceListItem.fromJson(asJsonObject(json)),
        (device) => device.toJson(),
        pathParams: {'id': deviceId},
        data: <String, Object?>{'roomId': roomId},
      );

  /// `PATCH /devices/:deviceId/control-strategy` (OWNER, ADMIN; plan
  /// §12.5). All three fields are sent; [targetTemperatureCelsius] must be
  /// within 0–100, [hysteresisCelsius] within 1–20 and [mode] a known mode,
  /// otherwise an [ArgumentError] is thrown before anything is sent.
  /// Never retried automatically.
  Future<ControlStrategyUpdateResult> updateControlStrategy(
    String deviceId, {
    required double targetTemperatureCelsius,
    required double hysteresisCelsius,
    required ControlStrategyMode mode,
  }) {
    _checkRange(targetTemperatureCelsius, 0, 100, 'targetTemperatureCelsius');
    _checkRange(hysteresisCelsius, 1, 20, 'hysteresisCelsius');
    if (mode == ControlStrategyMode.unknown) {
      throw ArgumentError.value(mode, 'mode', 'must be AUTO, OFF or MANUAL');
    }
    return _call(
      GiEndpoints.updateControlStrategy,
      (json) => ControlStrategyUpdateResult.fromJson(asJsonObject(json)),
      (result) => result.toJson(),
      pathParams: {'id': deviceId},
      data: {
        'targetTemperatureCelsius': targetTemperatureCelsius,
        'hysteresisCelsius': hysteresisCelsius,
        'mode': mode.name.toUpperCase(),
      },
    );
  }

  /// `GET /devices/:deviceId/schedules`, oldest first.
  Future<List<HeatingSchedule>> schedules(
    String deviceId, {
    CancelToken? cancelToken,
  }) => _call(
    GiEndpoints.schedulesList,
    (json) => [
      for (final row in asJsonList(json))
        HeatingSchedule.fromJson(asJsonObject(row)),
    ],
    (rows) => [for (final row in rows) row.toJson()],
    pathParams: {'id': deviceId},
    cancelToken: cancelToken,
  );

  /// `POST /devices/:deviceId/schedules` (OWNER, ADMIN): 201 with the row.
  /// The server reconciles the effective strategy right away. An input that
  /// breaks the DTO rules throws [ArgumentError] before anything is sent.
  /// Never retried automatically.
  Future<HeatingSchedule> createSchedule(
    String deviceId,
    HeatingScheduleInput input,
  ) {
    _checkSchedule(input.validate());
    return _call(
      GiEndpoints.scheduleCreate,
      (json) => HeatingSchedule.fromJson(asJsonObject(json)),
      (row) => row.toJson(),
      pathParams: {'id': deviceId},
      data: input.toJson(),
    );
  }

  /// `PATCH /devices/:deviceId/schedules/:scheduleId` (OWNER, ADMIN): only
  /// the fields set in [patch] are sent. Never retried automatically.
  Future<HeatingSchedule> updateSchedule(
    String deviceId,
    String scheduleId,
    HeatingSchedulePatch patch,
  ) {
    _checkSchedule(patch.validate());
    return _call(
      GiEndpoints.scheduleUpdate,
      (json) => HeatingSchedule.fromJson(asJsonObject(json)),
      (row) => row.toJson(),
      pathParams: {'id': deviceId, 'scheduleId': scheduleId},
      data: patch.toJson(),
    );
  }

  /// `DELETE /devices/:deviceId/schedules/:scheduleId` (OWNER, ADMIN): 204.
  /// Never retried automatically.
  Future<void> deleteSchedule(String deviceId, String scheduleId) =>
      _call<void>(
        GiEndpoints.scheduleRemove,
        (_) {},
        (_) => null,
        pathParams: {'id': deviceId, 'scheduleId': scheduleId},
        noContent: true,
      );

  static void _checkSchedule(Set<ScheduleInputProblem> problems) {
    if (problems.isNotEmpty) {
      throw ArgumentError.value(
        problems.map((p) => p.name).join(', '),
        'schedule',
        'breaks the server rules',
      );
    }
  }

  /// `GET /weather/current`; 503 → [EnvironmentNoData].
  Future<EnvironmentResult<WeatherEnvelope<CurrentWeather>>> weatherCurrent({
    String? homeId,
    CancelToken? cancelToken,
  }) => _weather(
    GiEndpoints.weatherCurrent,
    (json) => CurrentWeather.fromJson(asJsonObject(json)),
    (data) => data.toJson(),
    homeId,
    cancelToken,
  );

  /// `GET /weather/hourly`; 503 → [EnvironmentNoData].
  Future<EnvironmentResult<WeatherEnvelope<List<HourlyWeather>>>>
  weatherHourly({String? homeId, CancelToken? cancelToken}) => _weather(
    GiEndpoints.weatherHourly,
    (json) => [
      for (final row in asJsonList(json))
        HourlyWeather.fromJson(asJsonObject(row)),
    ],
    (rows) => [for (final row in rows) row.toJson()],
    homeId,
    cancelToken,
  );

  /// `GET /weather/daily`; 503 → [EnvironmentNoData].
  Future<EnvironmentResult<WeatherEnvelope<List<DailyWeather>>>> weatherDaily({
    String? homeId,
    CancelToken? cancelToken,
  }) => _weather(
    GiEndpoints.weatherDaily,
    (json) => [
      for (final row in asJsonList(json))
        DailyWeather.fromJson(asJsonObject(row)),
    ],
    (rows) => [for (final row in rows) row.toJson()],
    homeId,
    cancelToken,
  );

  Future<EnvironmentResult<WeatherEnvelope<T>>> _weather<T>(
    Endpoint endpoint,
    T Function(Object? json) decodeData,
    Object? Function(T data) encodeData,
    String? homeId,
    CancelToken? cancelToken,
  ) {
    final query = _homeQuery(homeId);
    return _environment(
      _call(
        endpoint,
        (json) => WeatherEnvelope.fromJson(asJsonObject(json), decodeData),
        (envelope) => envelope.toJson(encodeData),
        query: query,
        cancelToken: cancelToken,
      ),
    );
  }

  /// `POST /weather/refresh`: sent once; the `201` body is ignored, so the
  /// caller reads the weather again. 400 = no house location, 500 = the
  /// provider failed and nothing is cached.
  Future<void> weatherRefresh({String? homeId}) => _call<void>(
    GiEndpoints.weatherRefresh,
    (_) {},
    (_) => null,
    query: _homeQuery(homeId),
    noContent: true,
  );

  /// `GET /solar/current`; 400 (no house coordinates) →
  /// [EnvironmentNotConfigured].
  Future<EnvironmentResult<SolarStatus>> solarCurrent({
    String? homeId,
    CancelToken? cancelToken,
  }) {
    final query = _homeQuery(homeId);
    return _environment(
      _call(
        GiEndpoints.solarCurrent,
        (json) => SolarStatus.fromJson(asJsonObject(json)),
        (solar) => solar.toJson(),
        query: query,
        cancelToken: cancelToken,
      ),
    );
  }

  /// `GET /pv/forecast`; 400 (no coordinates or no PV) →
  /// [EnvironmentNotConfigured], 500 (Open-Meteo failed) →
  /// [EnvironmentNoData].
  Future<EnvironmentResult<PvForecast>> pvForecast({
    String? homeId,
    CancelToken? cancelToken,
  }) {
    final query = _homeQuery(homeId);
    return _environment(
      _call(
        GiEndpoints.pvForecast,
        (json) => PvForecast.fromJson(asJsonObject(json)),
        (forecast) => forecast.toJson(),
        query: query,
        cancelToken: cancelToken,
      ),
    );
  }

  /// Maps the "nothing to show" answers of the environment endpoints (400
  /// `HTTP_400`, 500, 503); every other failure is rethrown.
  static Future<EnvironmentResult<T>> _environment<T>(Future<T> call) async {
    try {
      return EnvironmentAvailable(await call);
    } on ApiFailure catch (failure) {
      return switch (failure) {
        DomainFailure(statusCode: 400, code: 'HTTP_400') =>
          EnvironmentNotConfigured<T>(),
        ServerFailure(statusCode: 500 || 503) => EnvironmentNoData<T>(),
        _ => throw failure,
      };
    }
  }

  /// `GET /devices/:id/pv-heating-plan`.
  Future<PvHeatingPlan> pvHeatingPlan(
    String deviceId, {
    CancelToken? cancelToken,
  }) => _call(
    GiEndpoints.pvHeatingPlan,
    (json) => PvHeatingPlan.fromJson(asJsonObject(json)),
    (plan) => plan.toJson(),
    pathParams: {'id': deviceId},
    cancelToken: cancelToken,
  );

  /// `GET /devices/:id/events`: the newest [limit] (1-500, [RangeError]
  /// otherwise) events of the device journal, newest first. There is no
  /// cursor, so a full answer may be cut: older events cannot be read.
  /// [severity] and [module] narrow the answer when given.
  Future<DeviceEvents> deviceEvents(
    String deviceId, {
    int limit = DeviceEventsPaging.defaultLimit,
    String? severity,
    String? module,
    CancelToken? cancelToken,
  }) {
    RangeError.checkValueInInterval(
      limit,
      DeviceEventsPaging.minLimit,
      DeviceEventsPaging.maxLimit,
      'limit',
    );
    return _call(
      GiEndpoints.deviceEvents,
      (json) => DeviceEvents.fromJson(asJsonObject(json)),
      (events) => events.toJson(),
      pathParams: {'id': deviceId},
      query: {'limit': limit, 'severity': ?severity, 'module': ?module},
      cancelToken: cancelToken,
    );
  }

  /// `GET /homes/:homeId/members` (owners of the home only).
  Future<List<HomeMember>> homeMembers(
    String homeId, {
    CancelToken? cancelToken,
  }) => _call(
    GiEndpoints.homeMembers,
    (json) => [
      for (final member in asJsonList(json))
        HomeMember.fromJson(asJsonObject(member)),
    ],
    (members) => [for (final member in members) member.toJson()],
    pathParams: {'homeId': homeId},
    cancelToken: cancelToken,
  );

  /// `POST /homes/invitations/accept`: joins the home of [token]. A token
  /// that is invalid, expired or addressed to another account is a
  /// [NotFoundFailure] with `INVITE_INVALID`. Never retried; the token is
  /// not kept or logged.
  Future<AcceptedInvitation> acceptInvitation(String token) => _call(
    GiEndpoints.invitationAccept,
    (json) => AcceptedInvitation.fromJson(asJsonObject(json)),
    (accepted) => accepted.toJson(),
    data: {'token': token},
  );

  /// `PUT /homes/:homeId/members/:userId/role`: 204. 409 `LAST_OWNER` when
  /// it would leave the home without an owner.
  Future<void> changeMemberRole(String homeId, String userId, HomeRole role) =>
      _call<void>(
        GiEndpoints.memberRoleChange,
        (_) {},
        (_) => null,
        pathParams: {'homeId': homeId, 'userId': userId},
        data: {'role': HomeMember.roleWireName(role)},
        noContent: true,
      );

  /// `DELETE /homes/:homeId/members/:userId`: 204. [userId] may be the
  /// signed-in user (leaving the home). 409 `LAST_OWNER`.
  Future<void> removeMember(String homeId, String userId) => _call<void>(
    GiEndpoints.memberRemove,
    (_) {},
    (_) => null,
    pathParams: {'homeId': homeId, 'userId': userId},
    noContent: true,
  );

  /// `PATCH /homes/:homeId`: renames the home (its owners only). Surrounding
  /// spaces are dropped; a name that is not [isValidHomeName] is an
  /// [ArgumentError] before anything is sent. The answer is not read: ask
  /// [homes] again. Never retried.
  Future<void> renameHome(String homeId, String name) {
    if (!isValidHomeName(name)) {
      throw ArgumentError.value(name, 'name', 'must be 1-80 characters');
    }
    return _call<void>(
      GiEndpoints.homeRename,
      (_) {},
      (_) => null,
      pathParams: {'homeId': homeId},
      data: {'name': name.trim()},
      noContent: true,
    );
  }

  /// `POST /device-pairing`: claims the device that shows [code] for the home
  /// [homeId], optionally into its room [roomId]. [code] is as
  /// [normalizePairingCode] returns it; it is only sent in the body. A code
  /// or name GI Core would refuse is an [ArgumentError] before anything is
  /// sent (the error does not repeat the code). Never retried.
  Future<DevicePairing> claimPairing({
    required String code,
    required String name,
    required String homeId,
    String? roomId,
  }) {
    if (!isPairingCodeComplete(code)) {
      throw ArgumentError('the pairing code is incomplete');
    }
    if (!isValidPairingName(name)) {
      throw ArgumentError.value(name, 'name', 'must be 1-80 characters');
    }
    final body = {
      'code': code,
      'name': name.trim(),
      'homeId': _checkedHomeId(homeId),
      'roomId': ?roomId,
    };
    return _call(
      GiEndpoints.devicePairingClaim,
      (json) => DevicePairing.fromJson(asJsonObject(json)),
      (pairing) => pairing.toJson(),
      data: body,
    );
  }

  /// `GET /device-pairing/:id`.
  Future<DevicePairing> pairingStatus(
    String pairingId, {
    CancelToken? cancelToken,
  }) => _call(
    GiEndpoints.devicePairingStatus,
    (json) => DevicePairing.fromJson(asJsonObject(json)),
    (pairing) => pairing.toJson(),
    pathParams: {'pairingId': pairingId},
    cancelToken: cancelToken,
  );

  /// `DELETE /device-pairing/:id`. A finished pairing is answered as it is.
  Future<DevicePairing> cancelPairing(String pairingId) => _call(
    GiEndpoints.devicePairingCancel,
    (json) => DevicePairing.fromJson(asJsonObject(json)),
    (pairing) => pairing.toJson(),
    pathParams: {'pairingId': pairingId},
  );

  /// `POST /device-pairing/devices/:deviceId/unpair`. Never retried.
  Future<DeviceUnpairResult> unpairDevice(String deviceId) => _call(
    GiEndpoints.deviceUnpair,
    (json) => DeviceUnpairResult.fromJson(asJsonObject(json)),
    (result) => result.toJson(),
    pathParams: {'deviceId': deviceId},
  );

  /// `PUT /homes/devices/:deviceId/home`: 204. Moves the device to
  /// [targetHomeId] and takes it out of its room. The user must own both
  /// homes. Never retried.
  Future<void> moveDeviceToHome(String deviceId, String targetHomeId) {
    final homeId = _checkedHomeId(targetHomeId);
    return _call<void>(
      GiEndpoints.deviceHomeAssign,
      (_) {},
      (_) => null,
      pathParams: {'deviceId': deviceId},
      data: {'homeId': homeId},
      noContent: true,
    );
  }

  /// `GET /devices/:id/boiler/config` (any role; read access to the device's
  /// home). Older GI Core versions fail with [RouteAbsentFailure].
  Future<BoilerConfig> boilerConfig(
    String deviceId, {
    CancelToken? cancelToken,
  }) => _call(
    GiEndpoints.boilerConfig,
    (json) => BoilerConfig.fromJson(asJsonObject(json)),
    (config) => config.toJson(),
    pathParams: {'id': deviceId},
    cancelToken: cancelToken,
  );

  /// One request of `GET /devices/:deviceId/entities/:entityId/history`.
  /// [from]/[to] are sent as ISO UTC; omitted, the server uses the last
  /// 24 h. [limit] must be within 1–5000 ([RangeError] before sending
  /// otherwise). A full page holds the OLDEST samples of the range; use
  /// [entityHistoryAll] to read a whole range.
  Future<EntityHistory> entityHistory(
    String deviceId,
    String entityId, {
    DateTime? from,
    DateTime? to,
    int limit = HistoryPaging.defaultLimit,
    CancelToken? cancelToken,
  }) {
    RangeError.checkValueInInterval(
      limit,
      HistoryPaging.minLimit,
      HistoryPaging.maxLimit,
      'limit',
    );
    return _call(
      GiEndpoints.entityHistory,
      (json) => EntityHistory.fromJson(asJsonObject(json)),
      (history) => history.toJson(),
      pathParams: {'id': deviceId, 'entityId': entityId},
      query: {
        if (from != null) 'from': from.toUtc().toIso8601String(),
        if (to != null) 'to': to.toUtc().toIso8601String(),
        'limit': limit,
      },
      cancelToken: cancelToken,
    );
  }

  /// Reads every sample of [from]–[to] page by page (the next `from` is the
  /// last sample's instant; the repeated boundary sample is dropped), with
  /// at most [maxPages] requests. `complete` is false when [maxPages] ran
  /// out first or a full page could not advance (a burst of at least
  /// [pageLimit] samples at one instant).
  Future<({List<HistorySample> samples, bool complete})> entityHistoryAll(
    String deviceId,
    String entityId, {
    required DateTime from,
    required DateTime to,
    int pageLimit = HistoryPaging.maxLimit,
    int maxPages = 10,
    CancelToken? cancelToken,
  }) async {
    final pages = <EntityHistory>[];
    DateTime? next = from;
    var stuck = false;
    while (next != null && pages.length < maxPages) {
      final page = await entityHistory(
        deviceId,
        entityId,
        from: next,
        to: to,
        limit: pageLimit,
        cancelToken: cancelToken,
      );
      pages.add(page);
      next = HistoryPaging.nextFrom(page, pageLimit);
      stuck = HistoryPaging.isStuck(page, pageLimit);
    }
    return (
      samples: HistoryPaging.mergePages(pages),
      complete: next == null && !stuck,
    );
  }

  static void _checkRange(double value, int min, int max, String name) {
    if (!value.isFinite || value < min || value > max) {
      throw RangeError.range(value, min, max, name);
    }
  }

  /// Closes both HTTP clients and the session state stream.
  Future<void> close() async {
    _dio.close(force: true);
    // A refresh in flight is let finish: cutting it off could lose the
    // rotated token, which must reach the vault it came from.
    unawaited(
      session.settled().whenComplete(() => _sessionDio.close(force: true)),
    );
    await session.dispose();
    await _homeAccessChanges.close();
  }

  /// `POST /push/installations`: registers or refreshes a push token.
  /// Idempotent for `(user, appInstallId)`.
  Future<PushInstallation> registerPushInstallation(
    RegisterPushRequest request,
  ) => _call(
    GiEndpoints.pushInstallationRegister,
    (json) => PushInstallation.fromJson(asJsonObject(json)),
    (value) => value.toJson(),
    data: request.toJson(),
  );

  /// `GET /push/installations`: registered phones of the signed-in user.
  Future<List<PushInstallation>> pushInstallations({
    CancelToken? cancelToken,
  }) => _call(
    GiEndpoints.pushInstallationsList,
    (json) => [
      for (final row in asJsonList(json))
        PushInstallation.fromJson(asJsonObject(row)),
    ],
    (value) => [for (final row in value) row.toJson()],
    cancelToken: cancelToken,
  );

  /// `POST /push/installations/:appInstallId/test`: sends a test push.
  Future<PushTestResult> testPushInstallation(String appInstallId) => _call(
    GiEndpoints.pushInstallationTest,
    (json) => PushTestResult.fromJson(asJsonObject(json)),
    (value) => value.toJson(),
    pathParams: {'appInstallId': appInstallId},
  );

  /// `DELETE /push/installations/:appInstallId`: unregisters the phone.
  /// Treats `404 PUSH_INSTALLATION_NOT_FOUND` as success per contract §2.4.
  Future<void> removePushInstallation(String appInstallId) async {
    try {
      await _call<void>(
        GiEndpoints.pushInstallationRemove,
        (_) {},
        (_) => null,
        pathParams: {'appInstallId': appInstallId},
        noContent: true,
      );
    } on NotFoundFailure catch (failure) {
      if (failure.code == GiErrorCodes.pushInstallationNotFound) return;
      rethrow;
    }
  }

  /// `GET /notifications`: paginated notification history.
  Future<NotificationsPage> notifications({
    String? homeId,
    String? deviceId,
    NotificationCategory? category,
    NotificationSeverity? severity,
    bool? unreadOnly,
    bool? includeResolved,
    int? limit,
    String? cursor,
    CancelToken? cancelToken,
  }) {
    final checkedHome = _checkedHomeId(homeId);
    final query = <String, Object?>{
      'homeId': ?checkedHome,
      'deviceId': ?deviceId,
      if (category != null) 'category': category.wireValue,
      if (severity != null) 'severity': severity.wireValue,
      'unreadOnly': ?unreadOnly,
      'includeResolved': ?includeResolved,
      'limit': ?limit,
      'cursor': ?cursor,
    };
    return _call(
      GiEndpoints.notificationsList,
      (json) => NotificationsPage.fromJson(asJsonObject(json)),
      (value) => value.toJson(),
      query: query.isEmpty ? null : query,
      cancelToken: cancelToken,
    );
  }

  /// `GET /notifications/unread-count`: unread counters for badge sync.
  Future<UnreadNotificationsCount> unreadNotificationsCount({
    String? homeId,
    CancelToken? cancelToken,
  }) => _call(
    GiEndpoints.notificationsUnreadCount,
    (json) => UnreadNotificationsCount.fromJson(asJsonObject(json)),
    (value) => value.toJson(),
    query: _homeQuery(homeId),
    cancelToken: cancelToken,
  );

  /// `GET /notifications/stream`: SSE event stream for LAN live updates.
  /// Do not use through the remote gateway/relay (SSE is blocked there).
  Stream<NotificationStreamEvent> watchNotificationsStream({
    CancelToken? cancelToken,
  }) async* {
    final Response<ResponseBody> response;
    try {
      response = await _dio.get<ResponseBody>(
        GiEndpoints.notificationsStream.path,
        cancelToken: cancelToken,
        options: Options(
          responseType: ResponseType.stream,
          headers: const {'accept': 'text/event-stream'},
          receiveTimeout: const Duration(minutes: 10),
          extra: {endpointExtraKey: GiEndpoints.notificationsStream},
        ),
      );
    } on DioException catch (e) {
      throw mapDioException(e);
    }
    final stream = response.data?.stream;
    if (stream == null) return;
    yield* parseNotificationSseStream(stream);
  }

  /// `POST /notifications/:id/read`: 204.
  Future<void> markNotificationRead(String id) => _call<void>(
    GiEndpoints.notificationRead,
    (_) {},
    (_) => null,
    pathParams: {'id': id},
    noContent: true,
  );

  /// `POST /notifications/:id/unread`: 204.
  Future<void> markNotificationUnread(String id) => _call<void>(
    GiEndpoints.notificationUnread,
    (_) {},
    (_) => null,
    pathParams: {'id': id},
    noContent: true,
  );

  /// `POST /notifications/:id/dismiss`: 204.
  Future<void> dismissNotification(String id) => _call<void>(
    GiEndpoints.notificationDismiss,
    (_) {},
    (_) => null,
    pathParams: {'id': id},
    noContent: true,
  );

  /// `POST /notifications/read-all`: 200 `{updated}`.
  Future<MarkAllReadResult> markAllNotificationsRead({String? homeId}) => _call(
    GiEndpoints.notificationsReadAll,
    (json) => MarkAllReadResult.fromJson(asJsonObject(json)),
    (value) => value.toJson(),
    query: _homeQuery(homeId),
  );

  /// `GET /notifications/preferences`: per-category preferences.
  Future<List<NotificationPreference>> notificationPreferences({
    CancelToken? cancelToken,
  }) => _call(
    GiEndpoints.notificationPreferencesGet,
    (json) => [
      for (final row in asJsonList(json))
        NotificationPreference.fromJson(asJsonObject(row)),
    ],
    (value) => [for (final row in value) row.toJson()],
    cancelToken: cancelToken,
  );

  /// `PUT /notifications/preferences`: updates per-category preferences.
  Future<List<NotificationPreference>> updateNotificationPreferences(
    List<NotificationPreferencePatch> items,
  ) => _call(
    GiEndpoints.notificationPreferencesUpdate,
    (json) => [
      for (final row in asJsonList(json))
        NotificationPreference.fromJson(asJsonObject(row)),
    ],
    (value) => [for (final row in value) row.toJson()],
    data: {
      'items': [for (final item in items) item.toJson()],
    },
  );

  /// `GET /notifications/overrides`: global/home/device overrides.
  Future<List<NotificationOverride>> notificationOverrides({
    CancelToken? cancelToken,
  }) => _call(
    GiEndpoints.notificationOverridesGet,
    (json) => [
      for (final row in asJsonList(json))
        NotificationOverride.fromJson(asJsonObject(row)),
    ],
    (value) => [for (final row in value) row.toJson()],
    cancelToken: cancelToken,
  );

  /// `PUT /notifications/overrides`: updates global/home/device overrides.
  Future<List<NotificationOverride>> updateNotificationOverrides(
    List<NotificationOverrideInput> items,
  ) => _call(
    GiEndpoints.notificationOverridesUpdate,
    (json) => [
      for (final row in asJsonList(json))
        NotificationOverride.fromJson(asJsonObject(row)),
    ],
    (value) => [for (final row in value) row.toJson()],
    data: {
      'items': [for (final item in items) item.toJson()],
    },
  );

  /// [encode] turns the decoded value back into JSON for
  /// [DecodeMode.strict].
  Future<T> _call<T>(
    Endpoint endpoint,
    T Function(Object? json) decode,
    Object? Function(T value) encode, {
    Map<String, String> pathParams = const {},
    Map<String, Object?>? query,
    Object? data,
    bool noContent = false,
    CancelToken? cancelToken,
  }) => observeFailures(
    _onFailure,
    () => _send(
      endpoint,
      decode,
      encode,
      pathParams,
      query,
      data,
      noContent,
      cancelToken,
    ),
  );

  Future<T> _send<T>(
    Endpoint endpoint,
    T Function(Object? json) decode,
    Object? Function(T value) encode,
    Map<String, String> pathParams,
    Map<String, Object?>? query,
    Object? data,
    bool noContent,
    CancelToken? cancelToken,
  ) async {
    for (var attempt = 0; ; attempt++) {
      try {
        final response = await sendEndpoint(
          _dio,
          endpoint,
          pathParams: pathParams,
          query: query,
          data: data,
          cancelToken: cancelToken,
        );
        // A 204 has no body to decode (dio hands over an empty string).
        if (noContent) return decode(null);
        return decodeResponse<T>(
          endpoint,
          response,
          decode,
          mode: _decodeMode,
          encode: encode,
        );
      } on DioException catch (e) {
        final failure = mapDioException(e);
        if (failure case ForbiddenFailure(code: 'HTTP_403')
            when endpoint != GiEndpoints.authMe) {
          _reloadUser();
        }
        if (failure.isHomeAccessFailure && !_homeAccessChanges.isClosed) {
          final homeId =
              query?['homeId'] ?? (data is Map ? data['homeId'] : null);
          _homeAccessChanges.add(
            HomeAccessChange(
              code: failure.code,
              endpointId: endpoint.id,
              homeId: homeId is String ? homeId : null,
            ),
          );
        }
        final fromSession =
            e.requestOptions.extra[sessionFailureExtraKey] == true;
        if (fromSession ||
            !failure.isTransient ||
            attempt >= endpoint.maxRetries) {
          throw failure;
        }
        await Future<void>.delayed(_backoff(attempt));
      }
    }
  }

  /// [homeId], checked: non-empty and only for a GI Core with homes.
  String? _checkedHomeId(String? homeId) {
    if (homeId == null) return null;
    if (homeId.isEmpty) {
      throw ArgumentError.value(homeId, 'homeId', 'must not be empty');
    }
    if (_homeSupport != HomeSupport.supported) {
      throw ArgumentError.value(
        _homeSupport.name,
        'homeId',
        'may be sent only to a GI Core proven to have homes',
      );
    }
    return homeId;
  }

  Map<String, Object?>? _homeQuery(String? homeId) =>
      switch (_checkedHomeId(homeId)) {
        final String id => {'homeId': id},
        null => null,
      };

  /// RBAC denied a call: the role may have changed on the server, so the
  /// user is reloaded once (plan §8.2); concurrent denials share the reload
  /// and its failure only means the cached user stays.
  void _reloadUser() {
    _userReload ??= me()
        .then<void>((_) {}, onError: (Object _) {})
        .whenComplete(() => _userReload = null);
  }

  static Duration _defaultBackoff(int attempt) =>
      Duration(milliseconds: 500 * (attempt * 2 + 1));
}

/// Request body of `POST` and `PATCH /rooms`: only the keys that are set,
/// validated like the server does.
Map<String, Object?> _roomRequestBody({
  String? name,
  String? description,
  bool clearDescription = false,
  int? sortOrder,
}) {
  final trimmedName = name?.trim();
  if (trimmedName != null &&
      (trimmedName.isEmpty || trimmedName.length > 120)) {
    throw ArgumentError.value(name, 'name', 'must be 1-120 characters');
  }
  final trimmedDescription = description?.trim();
  if (trimmedDescription != null && trimmedDescription.length > 500) {
    throw ArgumentError.value(description, 'description', 'at most 500');
  }
  if (sortOrder != null && (sortOrder < 0 || sortOrder > 10000)) {
    throw ArgumentError.value(sortOrder, 'sortOrder', 'must be 0-10000');
  }
  return {
    'name': ?trimmedName,
    if (clearDescription) 'description': null,
    'description': ?trimmedDescription,
    'sortOrder': ?sortOrder,
  };
}
