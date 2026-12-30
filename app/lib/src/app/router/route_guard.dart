import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/history/domain/history_window.dart';

/// Route paths of the app.
abstract final class AppRoutes {
  static const connect = '/connect';
  static const setupRequired = '/setup-required';
  static const restore = '/restore';
  static const login = '/login';
  static const changePassword = '/change-password';

  /// "Odzyskiwanie hasła" with the recovery code (public, from login).
  static const recover = '/recover';
  static const home = '/home';
  static const settings = '/settings';

  /// The choice of a home, when there are several and none is chosen.
  static const selectHome = '/homes/select';

  /// Signed in with access to no home.
  static const noHome = '/homes/none';

  /// "Uwaga" (plan §15): its own tab.
  static const attention = '/attention';

  /// Notification Center and its detail route, under [attention] so that
  /// back leads there.
  static const notifications = '$attention/notifications';

  static String notificationDetail(String id) =>
      '$notifications/${Uri.encodeComponent(id)}';

  /// Notification & push settings under [settings].
  static const notificationSettings = '$settings/notifications';

  /// "Znajdź GI Home" with a profile saved (plan §9.2): the connect screen,
  /// opened from a failed restore. It stays open in every session phase; a
  /// candidate the user confirms keeps or replaces the profile.
  static const findAppliance = '/find-appliance';

  /// "Connect remotely (GI Cloud)"; open with or without a saved appliance.
  static const remoteConnect = '/remote-connect';

  /// "GI Cloud sign-in expired", before everything of a remote instance.
  static const cloudSignIn = '/cloud-sign-in';

  /// "Moje GI Home": the saved appliances. Open in every session phase while
  /// one is saved.
  static const instances = '/instances';

  /// The hidden experimental features screen (dev and beta), under
  /// Settings.
  static const experimental = '$settings/experimental';

  /// "Pomieszczenia" (every role may read; OWNER and ADMIN edit), under
  /// Settings.
  static const rooms = '$settings/rooms';

  /// Home, its members and joining a home, under [settings].
  static const homesManage = '$settings/homes';

  /// "Automatyzacje" (OWNER and ADMIN), under Settings.
  static const automations = '$settings/automations';

  /// "Profil i bezpieczeństwo" (plan §20 M3.5), under Settings.
  static const account = '$settings/account';

  /// Voluntary password change, under [account].
  static const accountPassword = '$account/password';

  /// The user's active sessions, under [account].
  static const accountSessions = '$account/sessions';

  /// Regenerating the recovery code, under [account].
  static const accountRecoveryCode = '$account/recovery-code';

  /// "Add device" (pairing by code), nested under Home. The code is never
  /// part of a route.
  static const addDevice = '$home/add-device';

  /// "Pogoda i słońce" (plan §4.2), nested under Home.
  static const weather = '$home/weather';

  /// Read-only details of device [id], nested under Home.
  static String device(String id) => '$home/devices/${Uri.encodeComponent(id)}';

  /// Read-only GI Boiler view (SHADOW) of device [id].
  static String deviceBoiler(String id) => '${device(id)}/boiler';

  /// The event journal of device [id].
  static String deviceEvents(String id) => '${device(id)}/events';

  /// Heating schedules of device [id] (plan §20 M3).
  static String deviceSchedules(String id) => '${device(id)}/schedules';

  /// Editor of a new heating schedule of device [id].
  static String newSchedule(String id) => '${deviceSchedules(id)}/new';

  /// Editor of heating schedule [scheduleId] of device [id].
  static String editSchedule(String id, String scheduleId) =>
      '${deviceSchedules(id)}/${Uri.encodeComponent(scheduleId)}';

  /// History of entity [entityId] of device [id] over [window] (plan §4.2).
  static String entityHistory(
    String id,
    String entityId, {
    HistoryWindow? window,
  }) =>
      '${device(id)}/history/${Uri.encodeComponent(entityId)}'
      '${window == null ? '' : '?$historyWindowParam=${window.name}'}';

  /// Query parameter of [entityHistory] naming the [HistoryWindow].
  static const historyWindowParam = 'window';

  /// Query parameter of a gate holding the shell location the user was
  /// headed to (a deep link, or a cold start into device details).
  static const fromParam = 'from';

  /// Whether [location] is a path inside the signed-in shell (never another
  /// host or scheme), so it is safe to return to after a gate.
  static bool isShellLocation(String location) {
    final uri = Uri.tryParse(location);
    if (uri == null || uri.hasScheme || uri.hasAuthority) return false;
    return uri.path == home ||
        uri.path.startsWith('$home/') ||
        uri.path == attention ||
        uri.path == notifications ||
        uri.path.startsWith('$notifications/') ||
        uri.path == settings ||
        uri.path == notificationSettings;
  }

  /// Routes that stand before the signed-in shell.
  static const Set<String> gates = {
    connect,
    setupRequired,
    restore,
    login,
    changePassword,
    recover,
    selectHome,
    noHome,
    cloudSignIn,
  };
}

/// Where the session is, as far as routing cares.
enum SessionPhase {
  /// The stored session is being restored.
  restoring,

  /// Restoring failed without ending the session (offline, vault, ...).
  restoreFailed,

  /// No session: never logged in, logged out or session lost.
  signedOut,

  signedIn;

  static SessionPhase of(AsyncValue<AuthState> auth) {
    if (auth.isLoading) return restoring;
    if (auth.hasError) return restoreFailed;
    return switch (auth.value) {
      AuthAuthenticated() => signedIn,
      AuthUnauthenticated() || AuthSessionLost() => signedOut,
      AuthUnknown() || null => restoring,
    };
  }
}

/// Whether the homes of the user stand before the shell.
enum HomeGate {
  /// Nothing to do first (including a GI Core without homes, and homes not
  /// read yet).
  none,

  /// One of several homes has to be chosen.
  select,

  /// There is no home the user may access.
  noHome,
}

/// Everything the redirect depends on.
@immutable
final class RouteGuardState {
  const new({
    required this.hasProfile,
    required this.applianceInitialized,
    required this.session,
    required this.mustChangePassword,
    this.homes = HomeGate.none,
    this.cloudSignInRequired = false,
    this.cloudSignInOffered = false,
  });

  final bool hasProfile;
  final bool applianceInitialized;
  final SessionPhase session;
  final bool mustChangePassword;
  final HomeGate homes;

  /// The instance in use is reached only through GI Cloud, which has to be
  /// signed in to.
  final bool cloudSignInRequired;

  /// The instance in use also has a way at home, so signing in to GI Cloud
  /// is open to the user but never forced.
  final bool cloudSignInOffered;

  @override
  bool operator ==(Object other) =>
      other is RouteGuardState &&
      other.hasProfile == hasProfile &&
      other.applianceInitialized == applianceInitialized &&
      other.session == session &&
      other.mustChangePassword == mustChangePassword &&
      other.homes == homes &&
      other.cloudSignInRequired == cloudSignInRequired &&
      other.cloudSignInOffered == cloudSignInOffered;

  @override
  int get hashCode => Object.hash(
    hasProfile,
    applianceInitialized,
    session,
    mustChangePassword,
    homes,
    cloudSignInRequired,
    cloudSignInOffered,
  );

  @override
  String toString() =>
      'RouteGuardState(profile: $hasProfile, initialized: '
      '$applianceInitialized, session: ${session.name}, '
      'cloudSignIn: $cloudSignInRequired, '
      'mustChangePassword: $mustChangePassword, homes: ${homes.name})';
}

/// The redirect for [location] (path and query) under [state], or `null` to
/// stay.
///
/// Guards apply in order: the remote connect screen is always open; no
/// profile → connect; "Znajdź GI Home" and the saved appliances stay open
/// while a profile exists; an expired GI Cloud sign-in → its screen;
/// appliance not set up → setup required; session restoring or failed →
/// restore; signed out →
/// login (password recovery stays open); password change required →
/// change password; a home to choose or none to access → the home gates;
/// otherwise the shell.
/// A shell location (other than Home) stopped by the session gates travels
/// along as `?from=` and is opened once signed in. Each target is a fixed
/// point for the same state, so redirects never loop.
String? resolveRedirect(RouteGuardState state, String location) {
  final uri = Uri.parse(location);
  final onGate = AppRoutes.gates.contains(uri.path);
  final requested = onGate
      ? uri.queryParameters[AppRoutes.fromParam]
      : location;
  final from =
      requested != null &&
          requested != AppRoutes.home &&
          AppRoutes.isShellLocation(requested)
      ? requested
      : null;

  String? goTo(String target, {bool keepFrom = false}) {
    if (uri.path == target) return null;
    if (!keepFrom || from == null) return target;
    return Uri(
      path: target,
      queryParameters: {AppRoutes.fromParam: from},
    ).toString();
  }

  if (uri.path == AppRoutes.remoteConnect) return null;
  if (!state.hasProfile) return goTo(AppRoutes.connect);
  if (uri.path == AppRoutes.findAppliance || uri.path == AppRoutes.instances) {
    return null;
  }
  if (state.cloudSignInOffered && uri.path == AppRoutes.cloudSignIn) {
    return null;
  }
  if (state.cloudSignInRequired) {
    return goTo(AppRoutes.cloudSignIn, keepFrom: true);
  }
  if (!state.applianceInitialized) return goTo(AppRoutes.setupRequired);
  switch (state.session) {
    case SessionPhase.restoring || SessionPhase.restoreFailed:
      return goTo(AppRoutes.restore, keepFrom: true);
    case SessionPhase.signedOut:
      // Recovering the password is the other way in.
      if (uri.path == AppRoutes.recover) return null;
      return goTo(AppRoutes.login, keepFrom: true);
    case SessionPhase.signedIn:
      break;
  }
  if (state.mustChangePassword) {
    return goTo(AppRoutes.changePassword, keepFrom: true);
  }
  switch (state.homes) {
    case HomeGate.select:
      return goTo(AppRoutes.selectHome, keepFrom: true);
    case HomeGate.noHome:
      return goTo(AppRoutes.noHome, keepFrom: true);
    case HomeGate.none:
      break;
  }
  return onGate ? from ?? AppRoutes.home : null;
}
