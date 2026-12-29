import 'package:gi_core_api/src/catalog/endpoint.dart';
import 'package:gi_core_api/src/models/enums.dart';

const _public = <UserRole>{};
const Set<UserRole> _anyRole = {
  UserRole.owner,
  UserRole.admin,
  UserRole.user,
  UserRole.service,
};

/// Device control and appliance administration (`WRITE_ROLES` in
/// `devices.controller.ts`).
const Set<UserRole> _writeRoles = {UserRole.owner, UserRole.admin};

/// MVP endpoint catalog (plan §4.1, §6.2). Paths are relative to `/api/v1`.
abstract final class GiEndpoints {
  static const healthLive = Endpoint(
    id: 'HealthController_live',
    method: HttpMethod.get,
    path: '/health/live',
    roles: _public,
    timeout: TimeoutClass.read,
    milestone: Milestone.m1,
    feature: 'connect',
  );

  static const setupStatus = Endpoint(
    id: 'SetupController_getStatus',
    method: HttpMethod.get,
    path: '/setup/status',
    roles: _public,
    timeout: TimeoutClass.read,
    milestone: Milestone.m1,
    feature: 'connect',
    maxRetries: 2,
  );

  /// Rate limited to 5 attempts per minute per IP; never refreshes.
  static const authLogin = Endpoint(
    id: 'AuthController_login',
    method: HttpMethod.post,
    path: '/auth/login',
    roles: _public,
    timeout: TimeoutClass.write,
    milestone: Milestone.m1,
    feature: 'auth',
  );

  /// Takes the refresh token, no Bearer; owned exclusively by
  /// `AuthSessionManager`.
  static const authRefresh = Endpoint(
    id: 'AuthController_refresh',
    method: HttpMethod.post,
    path: '/auth/refresh',
    roles: _public,
    timeout: TimeoutClass.refresh,
    milestone: Milestone.m1,
    feature: 'session',
    refreshCredential: true,
  );

  static const authLogout = Endpoint(
    id: 'AuthController_logout',
    method: HttpMethod.post,
    path: '/auth/logout',
    roles: _anyRole,
    timeout: TimeoutClass.write,
    milestone: Milestone.m1,
    feature: 'settings',
  );

  static const authMe = Endpoint(
    id: 'AuthController_getMe',
    method: HttpMethod.get,
    path: '/auth/me',
    roles: _anyRole,
    timeout: TimeoutClass.read,
    milestone: Milestone.m1,
    feature: 'session',
    maxRetries: 2,
  );

  static const usersMeProfile = Endpoint(
    id: 'UsersController_getProfile',
    method: HttpMethod.get,
    path: '/users/me/profile',
    roles: _anyRole,
    timeout: TimeoutClass.read,
    milestone: Milestone.m1,
    feature: 'session',
    maxRetries: 2,
  );

  static const usersMeChangePassword = Endpoint(
    id: 'UsersController_changePassword',
    method: HttpMethod.post,
    path: '/users/me/change-password',
    roles: _anyRole,
    timeout: TimeoutClass.write,
    milestone: Milestone.m1,
    feature: 'password',
  );

  /// `GET /homes`: the homes the user can access, with the role in each. An
  /// older GI Core answers `HTTP_404`, which is how homes are detected.
  static const homesList = Endpoint(
    id: 'HomesController_list',
    method: HttpMethod.get,
    path: '/homes',
    roles: _anyRole,
    timeout: TimeoutClass.read,
    milestone: Milestone.m4,
    feature: 'homes',
    maxRetries: 2,
    addedIn: '0690b4f',
  );

  static const roomsList = Endpoint(
    id: 'RoomsController_list',
    method: HttpMethod.get,
    path: '/rooms',
    roles: _anyRole,
    timeout: TimeoutClass.read,
    milestone: Milestone.m1,
    feature: 'home',
    maxRetries: 2,
    homeScope: HomeScope.query,
  );

  /// Called with `?limit=100` (the server maximum).
  static const devicesList = Endpoint(
    id: 'DevicesController_list',
    method: HttpMethod.get,
    path: '/devices',
    roles: _anyRole,
    timeout: TimeoutClass.read,
    milestone: Milestone.m1,
    feature: 'home',
    maxRetries: 2,
    homeScope: HomeScope.query,
  );

  static const devicesDetail = Endpoint(
    id: 'DevicesController_get',
    method: HttpMethod.get,
    path: '/devices/{id}',
    roles: _anyRole,
    timeout: TimeoutClass.read,
    milestone: Milestone.m1,
    feature: 'device',
    maxRetries: 2,
  );

  /// `GET /settings/system`: device name, locale and timezone.
  static const settingsSystem = Endpoint(
    id: 'SettingsController_getSystem',
    method: HttpMethod.get,
    path: '/settings/system',
    roles: {UserRole.owner, UserRole.admin, UserRole.service},
    timeout: TimeoutClass.read,
    milestone: Milestone.m2,
    feature: 'settings',
    maxRetries: 2,
  );

  /// `GET /appliance/updates/status`: last update check, the source of the
  /// best-effort running version (plan §16).
  static const applianceUpdatesStatus = Endpoint(
    id: 'ApplianceUpdateController_getStatus',
    method: HttpMethod.get,
    path: '/appliance/updates/status',
    roles: _writeRoles,
    timeout: TimeoutClass.read,
    milestone: Milestone.m2,
    feature: 'settings',
    maxRetries: 2,
  );

  /// `PUT /devices/:id/entities/:entityId/state` with `{"state": bool}`
  /// (plan §12.2). Not idempotent from the user's point of view: never
  /// retried, never queued.
  static const setSwitchState = Endpoint(
    id: 'DeviceEspHomeSyncController_setSwitchState',
    method: HttpMethod.put,
    path: '/devices/{id}/entities/{entityId}/state',
    roles: _writeRoles,
    timeout: TimeoutClass.write,
    milestone: Milestone.m2,
    feature: 'device',
  );

  /// `PATCH /devices/:id`; the app only sends `{"heatingSuspended": bool}`
  /// (plan §12.1).
  static const updateDevice = Endpoint(
    id: 'DevicesController_update',
    method: HttpMethod.patch,
    path: '/devices/{id}',
    roles: _writeRoles,
    timeout: TimeoutClass.write,
    milestone: Milestone.m2,
    feature: 'device',
  );

  /// `GET /automations` (OWNER, ADMIN): a plain array of rule rows with
  /// their last ten executions. Never called for USER.
  static const automationsList = Endpoint(
    id: 'AutomationsController_list',
    method: HttpMethod.get,
    path: '/automations',
    roles: _writeRoles,
    timeout: TimeoutClass.read,
    milestone: Milestone.m4,
    feature: 'automations',
    maxRetries: 2,
    homeScope: HomeScope.query,
  );

  /// `PATCH /automations/:id/enabled` with `{"enabled": bool}` (OWNER,
  /// ADMIN). Never retried or queued (ADR 0015).
  static const automationsSetEnabled = Endpoint(
    id: 'AutomationsController_setEnabled',
    method: HttpMethod.patch,
    path: '/automations/{id}/enabled',
    roles: _writeRoles,
    timeout: TimeoutClass.write,
    milestone: Milestone.m4,
    feature: 'automations',
  );

  /// `DELETE /automations/:id` (OWNER, ADMIN): answers 200
  /// `{"deleted": true}`, not 204. Irreversible.
  static const automationsDelete = Endpoint(
    id: 'AutomationsController_remove',
    method: HttpMethod.delete,
    path: '/automations/{id}',
    roles: _writeRoles,
    timeout: TimeoutClass.write,
    milestone: Milestone.m4,
    feature: 'automations',
  );

  /// `POST /rooms` (OWNER, ADMIN): answers 201 with the new room.
  static const roomsCreate = Endpoint(
    id: 'RoomsController_create',
    method: HttpMethod.post,
    path: '/rooms',
    roles: _writeRoles,
    timeout: TimeoutClass.write,
    milestone: Milestone.m4,
    feature: 'rooms',
    homeScope: HomeScope.body,
  );

  /// `PATCH /rooms/:id` (OWNER, ADMIN).
  static const roomsUpdate = Endpoint(
    id: 'RoomsController_update',
    method: HttpMethod.patch,
    path: '/rooms/{id}',
    roles: _writeRoles,
    timeout: TimeoutClass.write,
    milestone: Milestone.m4,
    feature: 'rooms',
  );

  /// `PATCH /devices/:id/control-strategy` (plan §12.5).
  static const updateControlStrategy = Endpoint(
    id: 'DevicesController_updateControlStrategy',
    method: HttpMethod.patch,
    path: '/devices/{id}/control-strategy',
    roles: _writeRoles,
    timeout: TimeoutClass.write,
    milestone: Milestone.m2,
    feature: 'device',
  );

  /// `GET /devices/:deviceId/schedules`: plain array, oldest first. Also a
  /// cheap feature probe (plan §16).
  static const schedulesList = Endpoint(
    id: 'HeatingScheduleController_list',
    method: HttpMethod.get,
    path: '/devices/{id}/schedules',
    roles: _anyRole,
    timeout: TimeoutClass.read,
    milestone: Milestone.m3,
    feature: 'schedules',
    maxRetries: 2,
  );

  /// `POST /devices/:deviceId/schedules`: 201 with the new row.
  static const scheduleCreate = Endpoint(
    id: 'HeatingScheduleController_create',
    method: HttpMethod.post,
    path: '/devices/{id}/schedules',
    roles: _writeRoles,
    timeout: TimeoutClass.write,
    milestone: Milestone.m3,
    feature: 'schedules',
  );

  /// `PATCH /devices/:deviceId/schedules/:scheduleId`: 200 with the row.
  static const scheduleUpdate = Endpoint(
    id: 'HeatingScheduleController_update',
    method: HttpMethod.patch,
    path: '/devices/{id}/schedules/{scheduleId}',
    roles: _writeRoles,
    timeout: TimeoutClass.write,
    milestone: Milestone.m3,
    feature: 'schedules',
  );

  /// `DELETE /devices/:deviceId/schedules/:scheduleId`: 204, empty body.
  static const scheduleRemove = Endpoint(
    id: 'HeatingScheduleController_remove',
    method: HttpMethod.delete,
    path: '/devices/{id}/schedules/{scheduleId}',
    roles: _writeRoles,
    timeout: TimeoutClass.write,
    milestone: Milestone.m3,
    feature: 'schedules',
  );

  /// `GET /weather/current`. 503 `HTTP_503` means "no data yet", not an
  /// outage, so it is not retried. Never probe weather by status code.
  static const weatherCurrent = Endpoint(
    id: 'EnvironmentController_current',
    method: HttpMethod.get,
    path: '/weather/current',
    roles: _anyRole,
    timeout: TimeoutClass.read,
    milestone: Milestone.m3,
    feature: 'weather',
    homeScope: HomeScope.query,
  );

  /// `GET /weather/hourly` (at most 72 rows). 503 = no data.
  static const weatherHourly = Endpoint(
    id: 'EnvironmentController_hourly',
    method: HttpMethod.get,
    path: '/weather/hourly',
    roles: _anyRole,
    timeout: TimeoutClass.read,
    milestone: Milestone.m3,
    feature: 'weather',
    homeScope: HomeScope.query,
  );

  /// `GET /weather/daily`. 503 = no data.
  static const weatherDaily = Endpoint(
    id: 'EnvironmentController_daily',
    method: HttpMethod.get,
    path: '/weather/daily',
    roles: _anyRole,
    timeout: TimeoutClass.read,
    milestone: Milestone.m3,
    feature: 'weather',
    homeScope: HomeScope.query,
  );

  /// `GET /solar/current`. 400 `HTTP_400` = no house coordinates.
  static const solarCurrent = Endpoint(
    id: 'EnvironmentController_solarCurrent',
    method: HttpMethod.get,
    path: '/solar/current',
    roles: _anyRole,
    timeout: TimeoutClass.read,
    milestone: Milestone.m3,
    feature: 'weather',
    maxRetries: 2,
    homeScope: HomeScope.query,
  );

  /// `POST /weather/refresh`: GI Core asks the weather provider again. The
  /// answer (`201`, its raw cache row) is ignored; the weather is read
  /// again instead. Never retried or replayed.
  static const weatherRefresh = Endpoint(
    id: 'EnvironmentController_refresh',
    method: HttpMethod.post,
    path: '/weather/refresh',
    roles: {UserRole.owner, UserRole.admin, UserRole.service},
    timeout: TimeoutClass.write,
    milestone: Milestone.m3,
    feature: 'weather',
    homeScope: HomeScope.query,
  );

  /// `GET /pv/forecast`. 400 = no coordinates or no PV; 500 = Open-Meteo
  /// failed (no data). Not retried: a 5xx here is an upstream failure.
  static const pvForecast = Endpoint(
    id: 'EnvironmentController_pvForecast',
    method: HttpMethod.get,
    path: '/pv/forecast',
    roles: _anyRole,
    timeout: TimeoutClass.read,
    milestone: Milestone.m3,
    feature: 'weather',
    homeScope: HomeScope.query,
  );

  /// `GET /devices/:id/pv-heating-plan`; never fails for a missing PV setup.
  static const pvHeatingPlan = Endpoint(
    id: 'PvHeatingController_getPlan',
    method: HttpMethod.get,
    path: '/devices/{id}/pv-heating-plan',
    roles: _anyRole,
    timeout: TimeoutClass.read,
    milestone: Milestone.m3,
    feature: 'device',
    maxRetries: 2,
  );

  /// `GET /devices/:id/boiler/config`: what a GI Boiler reports about its
  /// configuration (read only; the app never calls the `PUT` of this path).
  /// Older GI Core versions answer `HTTP_404`.
  static const boilerConfig = Endpoint(
    id: 'BoilerConfigController_get',
    method: HttpMethod.get,
    path: '/devices/{id}/boiler/config',
    roles: _anyRole,
    timeout: TimeoutClass.read,
    milestone: Milestone.m4,
    feature: 'boiler',
    maxRetries: 2,
    addedIn: '0690b4f',
  );

  /// `GET /devices/:id/events?limit=&severity=&module=&code=`: the device
  /// event journal, newest first, at most `limit` (1-500) entries and no
  /// cursor. Older GI Core versions answer `HTTP_404`.
  static const deviceEvents = Endpoint(
    id: 'DeviceEventsController_list',
    method: HttpMethod.get,
    path: '/devices/{id}/events',
    roles: _anyRole,
    timeout: TimeoutClass.read,
    milestone: Milestone.m4,
    feature: 'events',
    maxRetries: 2,
    addedIn: '0690b4f',
  );

  /// `GET /homes/:homeId/members`: the members of a home; only its owners
  /// may read them (403 `HOME_FORBIDDEN` otherwise).
  static const homeMembers = Endpoint(
    id: 'HomesController_members',
    method: HttpMethod.get,
    path: '/homes/{homeId}/members',
    roles: _anyRole,
    timeout: TimeoutClass.read,
    milestone: Milestone.m4,
    feature: 'homes',
    maxRetries: 2,
    addedIn: '0690b4f',
  );

  /// `POST /homes/invitations/accept` with `{token}`: 200 `{homeId, role}`.
  /// The token is a secret; it only ever travels in this body.
  static const invitationAccept = Endpoint(
    id: 'HomesController_accept',
    method: HttpMethod.post,
    path: '/homes/invitations/accept',
    roles: _anyRole,
    timeout: TimeoutClass.write,
    milestone: Milestone.m4,
    feature: 'homes',
    addedIn: '0690b4f',
  );

  /// `PUT /homes/:homeId/members/:userId/role` with `{role}`: 204; only an
  /// owner of the home; 409 `LAST_OWNER`.
  static const memberRoleChange = Endpoint(
    id: 'HomesController_role',
    method: HttpMethod.put,
    path: '/homes/{homeId}/members/{userId}/role',
    roles: _anyRole,
    timeout: TimeoutClass.write,
    milestone: Milestone.m4,
    feature: 'homes',
    addedIn: '0690b4f',
  );

  /// `DELETE /homes/:homeId/members/:userId`: 204; an owner removes anyone,
  /// any member may remove themselves; 409 `LAST_OWNER`.
  static const memberRemove = Endpoint(
    id: 'HomesController_remove',
    method: HttpMethod.delete,
    path: '/homes/{homeId}/members/{userId}',
    roles: _anyRole,
    timeout: TimeoutClass.write,
    milestone: Milestone.m4,
    feature: 'homes',
    addedIn: '0690b4f',
  );

  /// `PATCH /homes/:homeId` with `{name}` (1-80 characters): 200; only an
  /// owner of the home. The body of the answer is not part of the contract
  /// and is not read.
  static const homeRename = Endpoint(
    id: 'HomesController_rename',
    method: HttpMethod.patch,
    path: '/homes/{homeId}',
    roles: _anyRole,
    timeout: TimeoutClass.write,
    milestone: Milestone.m4,
    feature: 'homes',
    addedIn: '0690b4f',
  );

  /// `PUT /homes/devices/:deviceId/home` with `{homeId}`: 204; the user must
  /// be an owner of both the device's home and the target. The device leaves
  /// its room.
  static const deviceHomeAssign = Endpoint(
    id: 'HomesController_moveDevice',
    method: HttpMethod.put,
    path: '/homes/devices/{deviceId}/home',
    roles: _anyRole,
    timeout: TimeoutClass.write,
    milestone: Milestone.m4,
    feature: 'homes',
    homeScope: HomeScope.body,
    addedIn: '0690b4f',
  );

  /// `POST /device-pairing` with `{code, name, homeId, roomId?}`: 201 with
  /// the pairing. The same code sent again for the same GI Core answers the
  /// same pairing.
  static const devicePairingClaim = Endpoint(
    id: 'DevicePairingController_claim',
    method: HttpMethod.post,
    path: '/device-pairing',
    roles: {UserRole.owner, UserRole.admin},
    timeout: TimeoutClass.write,
    milestone: Milestone.m4,
    feature: 'pairing',
    homeScope: HomeScope.body,
    addedIn: '8644a96',
  );

  /// `GET /device-pairing/:id`. Asking also advances the pairing on GI Core.
  static const devicePairingStatus = Endpoint(
    id: 'DevicePairingController_status',
    method: HttpMethod.get,
    path: '/device-pairing/{pairingId}',
    roles: {UserRole.owner, UserRole.admin},
    timeout: TimeoutClass.read,
    milestone: Milestone.m4,
    feature: 'pairing',
    addedIn: '8644a96',
  );

  /// `DELETE /device-pairing/:id`: 200 with the pairing as it ended.
  static const devicePairingCancel = Endpoint(
    id: 'DevicePairingController_cancel',
    method: HttpMethod.delete,
    path: '/device-pairing/{pairingId}',
    roles: {UserRole.owner, UserRole.admin},
    timeout: TimeoutClass.write,
    milestone: Milestone.m4,
    feature: 'pairing',
    addedIn: '8644a96',
  );

  /// `POST /device-pairing/devices/:deviceId/unpair`: revokes the device's
  /// credentials and releases its serial number.
  static const deviceUnpair = Endpoint(
    id: 'DevicePairingController_unpair',
    method: HttpMethod.post,
    path: '/device-pairing/devices/{deviceId}/unpair',
    roles: {UserRole.owner, UserRole.admin},
    timeout: TimeoutClass.write,
    milestone: Milestone.m4,
    feature: 'pairing',
    addedIn: '8644a96',
  );

  /// `GET /devices/:deviceId/entities/:entityId/history?from=&to=&limit=`.
  static const entityHistory = Endpoint(
    id: 'HistoryController_getEntityHistory',
    method: HttpMethod.get,
    path: '/devices/{id}/entities/{entityId}/history',
    roles: _anyRole,
    timeout: TimeoutClass.read,
    milestone: Milestone.m3,
    feature: 'history',
    maxRetries: 2,
  );

  /// `GET /auth/sessions`: the user's live sessions, newest first; `current`
  /// marks this phone. Also a cheap feature probe (plan §16).
  static const authSessionsList = Endpoint(
    id: 'AuthController_listSessions',
    method: HttpMethod.get,
    path: '/auth/sessions',
    roles: _anyRole,
    timeout: TimeoutClass.read,
    milestone: Milestone.m3,
    feature: 'sessions',
    maxRetries: 2,
  );

  /// `DELETE /auth/sessions/:sessionId`: 204, idempotent. Revoking the
  /// current session ends it locally too.
  static const authSessionRevoke = Endpoint(
    id: 'AuthController_revokeSession',
    method: HttpMethod.delete,
    path: '/auth/sessions/{sessionId}',
    roles: _anyRole,
    timeout: TimeoutClass.write,
    milestone: Milestone.m3,
    feature: 'sessions',
  );

  /// `POST /auth/logout-all`: 204; revokes every session of the user,
  /// including this one, so the client logs out locally.
  static const authLogoutAll = Endpoint(
    id: 'AuthController_logoutAll',
    method: HttpMethod.post,
    path: '/auth/logout-all',
    roles: _anyRole,
    timeout: TimeoutClass.write,
    milestone: Milestone.m3,
    feature: 'sessions',
  );

  /// `POST /auth/recovery/regenerate`: 200 `{recoveryCode}`, shown once;
  /// the previous code stops working.
  static const authRecoveryRegenerate = Endpoint(
    id: 'AuthController_regenerateRecoveryCode',
    method: HttpMethod.post,
    path: '/auth/recovery/regenerate',
    roles: _anyRole,
    timeout: TimeoutClass.write,
    milestone: Milestone.m3,
    feature: 'recovery',
  );

  /// `POST /auth/recovery/reset` (public): 204; revokes every session of the
  /// user. Throttled to 5 requests per 15 minutes (429 `HTTP_429`).
  static const authRecoveryReset = Endpoint(
    id: 'AuthController_recoveryReset',
    method: HttpMethod.post,
    path: '/auth/recovery/reset',
    roles: _public,
    timeout: TimeoutClass.write,
    milestone: Milestone.m3,
    feature: 'recovery',
  );

  /// `PATCH /users/me/profile`: 200 with the profile (plan §13.2).
  static const usersMeProfileUpdate = Endpoint(
    id: 'UsersController_updateProfile',
    method: HttpMethod.patch,
    path: '/users/me/profile',
    roles: _anyRole,
    timeout: TimeoutClass.write,
    milestone: Milestone.m3,
    feature: 'settings',
  );

  /// `POST /push/installations`: registers or refreshes a push token.
  static const pushInstallationRegister = Endpoint(
    id: 'PushController_register',
    method: HttpMethod.post,
    path: '/push/installations',
    roles: _anyRole,
    timeout: TimeoutClass.write,
    milestone: Milestone.m4,
    feature: 'notifications',
    addedIn: 'push-v1',
  );

  /// `GET /push/installations`: registered phones of the signed-in user.
  static const pushInstallationsList = Endpoint(
    id: 'PushController_list',
    method: HttpMethod.get,
    path: '/push/installations',
    roles: _anyRole,
    timeout: TimeoutClass.read,
    milestone: Milestone.m4,
    feature: 'notifications',
    maxRetries: 2,
    addedIn: 'push-v1',
  );

  /// `POST /push/installations/:appInstallId/test`: sends a test push (1/10s).
  static const pushInstallationTest = Endpoint(
    id: 'PushController_test',
    method: HttpMethod.post,
    path: '/push/installations/{appInstallId}/test',
    roles: _anyRole,
    timeout: TimeoutClass.write,
    milestone: Milestone.m4,
    feature: 'notifications',
    addedIn: 'push-v1',
  );

  /// `DELETE /push/installations/:appInstallId`: unregisters the phone.
  static const pushInstallationRemove = Endpoint(
    id: 'PushController_remove',
    method: HttpMethod.delete,
    path: '/push/installations/{appInstallId}',
    roles: _anyRole,
    timeout: TimeoutClass.write,
    milestone: Milestone.m4,
    feature: 'notifications',
    addedIn: 'push-v1',
  );

  /// `GET /notifications`: paginated notification history.
  static const notificationsList = Endpoint(
    id: 'NotificationsController_list',
    method: HttpMethod.get,
    path: '/notifications',
    roles: _anyRole,
    timeout: TimeoutClass.read,
    milestone: Milestone.m4,
    feature: 'notifications',
    maxRetries: 2,
    homeScope: HomeScope.query,
    addedIn: 'push-v1',
  );

  /// `GET /notifications/unread-count`: unread counters for badge sync.
  static const notificationsUnreadCount = Endpoint(
    id: 'NotificationsController_unreadCount',
    method: HttpMethod.get,
    path: '/notifications/unread-count',
    roles: _anyRole,
    timeout: TimeoutClass.read,
    milestone: Milestone.m4,
    feature: 'notifications',
    maxRetries: 2,
    homeScope: HomeScope.query,
    addedIn: 'push-v1',
  );

  /// `GET /notifications/stream`: SSE stream for LAN live updates.
  static const notificationsStream = Endpoint(
    id: 'NotificationsController_stream',
    method: HttpMethod.get,
    path: '/notifications/stream',
    roles: _anyRole,
    timeout: TimeoutClass.read,
    milestone: Milestone.m4,
    feature: 'notifications',
    addedIn: 'push-v1',
  );

  /// `POST /notifications/:id/read`: 204.
  static const notificationRead = Endpoint(
    id: 'NotificationsController_markRead',
    method: HttpMethod.post,
    path: '/notifications/{id}/read',
    roles: _anyRole,
    timeout: TimeoutClass.write,
    milestone: Milestone.m4,
    feature: 'notifications',
    addedIn: 'push-v1',
  );

  /// `POST /notifications/:id/unread`: 204.
  static const notificationUnread = Endpoint(
    id: 'NotificationsController_markUnread',
    method: HttpMethod.post,
    path: '/notifications/{id}/unread',
    roles: _anyRole,
    timeout: TimeoutClass.write,
    milestone: Milestone.m4,
    feature: 'notifications',
    addedIn: 'push-v1',
  );

  /// `POST /notifications/:id/dismiss`: 204 (marks read and hides).
  static const notificationDismiss = Endpoint(
    id: 'NotificationsController_dismiss',
    method: HttpMethod.post,
    path: '/notifications/{id}/dismiss',
    roles: _anyRole,
    timeout: TimeoutClass.write,
    milestone: Milestone.m4,
    feature: 'notifications',
    addedIn: 'push-v1',
  );

  /// `POST /notifications/read-all`: 200 `{updated}`.
  static const notificationsReadAll = Endpoint(
    id: 'NotificationsController_markAllRead',
    method: HttpMethod.post,
    path: '/notifications/read-all',
    roles: _anyRole,
    timeout: TimeoutClass.write,
    milestone: Milestone.m4,
    feature: 'notifications',
    homeScope: HomeScope.query,
    addedIn: 'push-v1',
  );

  /// `GET /notifications/preferences`: per-category preferences.
  static const notificationPreferencesGet = Endpoint(
    id: 'NotificationsController_getPreferences',
    method: HttpMethod.get,
    path: '/notifications/preferences',
    roles: _anyRole,
    timeout: TimeoutClass.read,
    milestone: Milestone.m4,
    feature: 'notifications',
    maxRetries: 2,
    addedIn: 'push-v1',
  );

  /// `PUT /notifications/preferences`: updates per-category preferences.
  static const notificationPreferencesUpdate = Endpoint(
    id: 'NotificationsController_updatePreferences',
    method: HttpMethod.put,
    path: '/notifications/preferences',
    roles: _anyRole,
    timeout: TimeoutClass.write,
    milestone: Milestone.m4,
    feature: 'notifications',
    addedIn: 'push-v1',
  );

  /// `GET /notifications/overrides`: global/home/device overrides.
  static const notificationOverridesGet = Endpoint(
    id: 'NotificationsController_getOverrides',
    method: HttpMethod.get,
    path: '/notifications/overrides',
    roles: _anyRole,
    timeout: TimeoutClass.read,
    milestone: Milestone.m4,
    feature: 'notifications',
    maxRetries: 2,
    addedIn: 'push-v1',
  );

  /// `PUT /notifications/overrides`: updates global/home/device overrides.
  static const notificationOverridesUpdate = Endpoint(
    id: 'NotificationsController_updateOverrides',
    method: HttpMethod.put,
    path: '/notifications/overrides',
    roles: _anyRole,
    timeout: TimeoutClass.write,
    milestone: Milestone.m4,
    feature: 'notifications',
    addedIn: 'push-v1',
  );

  static const all = <Endpoint>[
    healthLive,
    setupStatus,
    authLogin,
    authRefresh,
    authLogout,
    authMe,
    usersMeProfile,
    usersMeChangePassword,
    homesList,
    roomsList,
    devicesList,
    devicesDetail,
    settingsSystem,
    applianceUpdatesStatus,
    setSwitchState,
    updateDevice,
    updateControlStrategy,
    automationsList,
    automationsSetEnabled,
    automationsDelete,
    roomsCreate,
    roomsUpdate,
    schedulesList,
    scheduleCreate,
    scheduleUpdate,
    scheduleRemove,
    weatherCurrent,
    weatherHourly,
    weatherDaily,
    weatherRefresh,
    solarCurrent,
    pvForecast,
    pvHeatingPlan,
    boilerConfig,
    deviceEvents,
    homeMembers,
    invitationAccept,
    memberRoleChange,
    memberRemove,
    homeRename,
    deviceHomeAssign,
    devicePairingClaim,
    devicePairingStatus,
    devicePairingCancel,
    deviceUnpair,
    entityHistory,
    authSessionsList,
    authSessionRevoke,
    authLogoutAll,
    authRecoveryRegenerate,
    authRecoveryReset,
    usersMeProfileUpdate,
    pushInstallationRegister,
    pushInstallationsList,
    pushInstallationTest,
    pushInstallationRemove,
    notificationsList,
    notificationsUnreadCount,
    notificationsStream,
    notificationRead,
    notificationUnread,
    notificationDismiss,
    notificationsReadAll,
    notificationPreferencesGet,
    notificationPreferencesUpdate,
    notificationOverridesGet,
    notificationOverridesUpdate,
  ];
}
