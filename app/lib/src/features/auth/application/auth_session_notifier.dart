import 'dart:async';

import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/lifecycle/app_foreground.dart';
import 'package:gi_home/src/features/account/application/account_controllers.dart';
import 'package:gi_home/src/features/appliance/application/appliance_profile_notifier.dart';
import 'package:gi_home/src/features/appliance/application/appliance_rebinder.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/appliance/application/instance_connection_manager.dart';
import 'package:gi_home/src/features/demo/application/demo_mode.dart';
import 'package:gi_home/src/features/devices/application/device_snapshot.dart';
import 'package:gi_home/src/features/diagnostics/application/diagnostic_report_sharer.dart';
import 'package:gi_home/src/features/diagnostics/application/diagnostics_providers.dart';
import 'package:gi_home/src/features/homes/application/home_store_provider.dart';
import 'package:gi_home/src/features/notifications/application/push_providers.dart';
import 'package:gi_home/src/features/notifications/data/push_install_store.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_session_notifier.g.dart';

/// The session state of the saved appliance, mirrored from
/// [AuthSessionManager.states].
///
/// * `AsyncLoading`: the stored session is being restored (cold start, or
///   after [retryRestore]).
/// * `AsyncError`: restoring failed without ending the session (appliance
///   unreachable, secure storage unavailable, different appliance); the
///   cookie is kept and the user can retry. An appliance that was reset
///   is not an error: its cookie is wiped and the profile marked as not set
///   up, so routing shows "Finish setup" (plan §9.3).
/// * `AsyncData`: [AuthUnauthenticated], [AuthSessionLost] (also when the
///   server rejected the stored session during restore) or
///   [AuthAuthenticated]. Later changes (a refresh that ends the session,
///   `/auth/me` updates) arrive through the session stream.
///
/// On every return to the foreground while signed in, the user is reloaded
/// with `GET /auth/me` and `GET /users/me/profile` (plan §7.6, §11), so a
/// role, `mustChangePassword` or language changed on the server reaches
/// routing and settings without a cold start. A restore that failed because
/// secure storage could not be read is retried on the next return to the
/// foreground (plan §7.1: e.g. the Keychain is locked until the first unlock
/// after boot).
///
/// Every signed-in user is recorded in the profile (`lastUserId`, plan
/// §7.1).
@Riverpod(keepAlive: true)
class AuthSessionNotifier extends _$AuthSessionNotifier {
  @override
  Future<AuthState> build() async {
    // A token deletion that failed (offline logout) is retried at the next
    // start, also when nobody is signed in.
    if (ref.read(pushInstallStoreProvider).tokenDeletionPending) {
      unawaited(
        ref.read(pushLifecycleProvider.notifier).retryPendingTokenDeletion(),
      );
    }
    final client = ref.watch(giCoreClientProvider);
    if (client == null) return const AuthState.unauthenticated();
    final profile = ref.read(applianceProfileProvider);
    if (profile == null || !profile.isInitialized) {
      return const AuthState.unauthenticated();
    }
    // What this restore learns belongs to this instance, even when another
    // one is in use by the time it ends.
    final profileId = profile.profileId;
    final run = ref;
    final snapshots = ref.read(deviceSnapshotKeeperProvider);
    final homes = ref.read(homeStoreProvider);
    // Captured before the restore: this instance may no longer be in use when
    // it ends, and its token still has to go.
    final pushStore = ref.read(pushInstallStoreProvider);
    final push = ref.read(pushLifecycleProvider.notifier);
    try {
      final restored = await client.restoreSession();
      // A session lost while restoring never reaches [_onSessionState]; what
      // was cached for it goes here, also when another instance is in use by
      // now.
      if (restored is AuthSessionLost) {
        unawaited(_stopPushFor(profileId, pushStore, push));
        unawaited(snapshots.wipe(profileId));
        unawaited(homes.wipeCache(profileId));
      }
      if (restored case AuthAuthenticated(:final user) when run.mounted) {
        _rememberUser(user, profileId);
      }
      return restored;
    } on ApplianceResetFailure {
      if (run.mounted) await forgetResetAppliance(run, profileId);
      return const AuthState.unauthenticated();
    } on ApiFailure catch (failure) {
      // A new address rebuilds the client, and this provider with it, so
      // the restore runs again there; this error is then discarded.
      // A routed instance's router searches for it by itself.
      if (_mayHaveMoved(failure) && !profile.isRouted && run.mounted) {
        await _rebindMovedAppliance(run);
      }
      rethrow;
    } finally {
      // Subscribing after restore() avoids setting state during build; no
      // event can be missed because nothing awaits in between.
      if (run.mounted) {
        final subscription = client.session.states.listen(_onSessionState);
        run.onDispose(subscription.cancel);
        _reloadUserOnResume(client);
      }
    }
  }

  /// The saved address did not lead to the saved appliance: it may have a
  /// new IP address (plan §9.3).
  static bool _mayHaveMoved(ApiFailure failure) => switch (failure) {
    UnreachableFailure() ||
    TimeoutFailure() ||
    DifferentApplianceFailure() => true,
    _ => false,
  };

  /// Looks for the saved appliance under its `.local` names; one with the
  /// same fingerprint becomes the profile's address, silently and with the
  /// session kept (plan §9.3). Best effort: on any failure the original
  /// restore error stands.
  Future<void> _rebindMovedAppliance(Ref run) async {
    await run
        .read(applianceRebinderProvider)
        .rebindIfMoved(stillWanted: () => run.mounted);
  }

  void _reloadUserOnResume(GiCoreClient client) {
    final foreground = ref.read(appForegroundProvider);
    var wasForeground = foreground.value;
    void onChange() {
      final resumed = foreground.value && !wasForeground;
      wasForeground = foreground.value;
      if (!resumed) return;
      if (state case AsyncError(error: VaultUnavailableFailure())
          when !state.isLoading) {
        retryRestore();
      } else if (client.session.state is AuthAuthenticated) {
        // Best effort: a failure keeps the cached user, and a lost session
        // already arrives through the session stream. The profile reloads
        // itself (`userProfileProvider`).
        unawaited(client.me().then<void>((_) {}, onError: (Object _) {}));
      }
    }

    foreground.addListener(onChange);
    ref.onDispose(() => foreground.removeListener(onChange));
  }

  void _onSessionState(AuthState next) {
    // `unknown` only precedes restore(); it never replaces a resolved state.
    if (next is AuthUnknown) return;
    if (next case AuthAuthenticated(:final user)) {
      final profileId = ref.read(applianceProfileProvider)?.profileId;
      if (profileId != null) _rememberUser(user, profileId);
    }
    final wasAuthenticated = state.value is AuthAuthenticated;
    state = AsyncData(next);
    // A session lost (revoked, expired, logout-all on another phone) or
    // ended locally (logout-all, revoking this phone's session) takes the
    // device list snapshot with it (plan §8.3).
    if (next is AuthSessionLost ||
        (next is AuthUnauthenticated && wasAuthenticated)) {
      _wipeSnapshot();
    }
    if (next is AuthSessionLost) {
      final lost = ref.read(applianceProfileProvider)?.profileId;
      if (lost != null) {
        unawaited(
          _stopPushFor(
            lost,
            ref.read(pushInstallStoreProvider),
            ref.read(pushLifecycleProvider.notifier),
          ),
        );
      }
    }
  }

  /// A session the server ended cannot remove its installation any more, so
  /// the token it was registered with goes.
  Future<void> _stopPushFor(
    String profileId,
    PushInstallStore store,
    PushLifecycleNotifier push,
  ) async {
    if (!store.tokenInstances.contains(profileId)) return;
    await push.markTokenDeletionPending();
    await push.retryPendingTokenDeletion();
  }

  void _wipeSnapshot() {
    final profileId = ref.read(applianceProfileProvider)?.profileId;
    if (profileId == null) return;
    unawaited(ref.read(deviceSnapshotKeeperProvider).wipe(profileId));
    unawaited(ref.read(homeStoreProvider).wipeCache(profileId));
  }

  void _rememberUser(CurrentUser user, String profileId) {
    if (!ref.mounted) return;
    unawaited(
      ref
          .read(applianceProfileProvider.notifier)
          .rememberUserId(user.id, profileId: profileId),
    );
  }

  GiCoreClient get _client {
    final client = ref.read(giCoreClientProvider);
    if (client == null) throw StateError('No appliance profile');
    return client;
  }

  /// Retries a failed restore (the "Try again" button).
  void retryRestore() => ref.invalidateSelf();

  /// Throws [ApiFailure]; on success the state becomes authenticated.
  Future<CurrentUser> login({
    required String email,
    required String password,
  }) async {
    final client = _client;
    final profileId = ref.read(applianceProfileProvider)?.profileId;
    final profiles = ref.read(applianceProfileProvider.notifier);
    final CurrentUser user;
    try {
      ref.read(pushLifecycleProvider.notifier).allowRegistration();
      user = await client.login(email: email, password: password);
    } on ApplianceResetFailure {
      if (ref.mounted && profileId != null) {
        await forgetResetAppliance(ref, profileId);
      }
      rethrow;
    }
    await profiles.rememberUser(
      email: email,
      userId: user.id,
      profileId: profileId,
    );
    // Older sessions are offered for removal in the shell (plan M3.5).
    if (ref.mounted &&
        ref.read(applianceProfileProvider)?.profileId == profileId) {
      ref.read(accountPromptsProvider.notifier).loggedIn();
    }
    return user;
  }

  /// Ends the session; local credentials (refresh cookie and access token)
  /// are always wiped, and so are the per-session preferences (the profile
  /// language) and the local diagnostics, including a report file left for
  /// the share sheet, and the device list snapshot (plan §8.3: logout clears
  /// secure storage, prefs and files). The language last applied for the
  /// user stays, so the login screen keeps it (plan §13.2); "Zmień
  /// użytkownika" and forgetting the appliance drop it.
  ///
  /// In demo mode it only ends the demo: nothing real is wiped.
  Future<LogoutResult> logout() async {
    if (_exitDemo()) return const LogoutResult(serverSessionEnded: true);
    final diagnostics = ref.read(diagnosticsServiceProvider);
    final reports = ref.read(reportDirectoryProvider);
    final snapshots = ref.read(deviceSnapshotKeeperProvider);
    final profileId = ref.read(applianceProfileProvider)?.profileId;
    final homes = ref.read(homeStoreProvider);
    // Contract §1 & §2.4: delete push installation BEFORE logout while the
    // Bearer token is still valid.
    await ref
        .read(pushLifecycleProvider.notifier)
        .unregisterCurrentDevice(client: _client, deleteLocalToken: true);
    final result = await _client.logout();
    // Not awaited: secure storage must never hold up leaving the session;
    // the wipe never throws.
    if (profileId != null) {
      unawaited(snapshots.wipe(profileId));
      unawaited(homes.wipeCache(profileId));
    }
    await diagnostics.clear();
    await DiagnosticReportSharer.deleteReports(reports);
    return result;
  }

  /// Revokes [session] on the server (`DELETE /auth/sessions/:id`). When
  /// it is this phone's, the session ends here as well and the per-session
  /// data goes as after [logout]. Throws [ApiFailure]; nothing local changes
  /// then.
  Future<void> revokeSession(AuthSessionInfo session) async {
    final wipe = _sessionDataWipe();
    if (session.current) {
      await ref
          .read(pushLifecycleProvider.notifier)
          .unregisterCurrentDevice(client: _client, deleteLocalToken: true);
    }
    try {
      await _client.revokeSession(session.id, current: session.current);
    } on ApiFailure {
      if (session.current) _resumePush();
      rethrow;
    }
    if (session.current) await wipe();
  }

  /// `POST /auth/logout-all`: every session of the user ends, this one
  /// included, so the per-session data goes as after [logout]. Throws
  /// [ApiFailure]; nothing local changes then.
  Future<void> logoutAll() async {
    final wipe = _sessionDataWipe();
    await ref
        .read(pushLifecycleProvider.notifier)
        .unregisterCurrentDevice(client: _client, deleteLocalToken: true);
    try {
      await _client.logoutAll();
    } on ApiFailure {
      _resumePush();
      rethrow;
    }
    await wipe();
  }

  /// The session stayed, so this phone is registered again.
  void _resumePush() {
    if (!ref.mounted) return;
    final push = ref.read(pushLifecycleProvider.notifier)..allowRegistration();
    unawaited(push.syncNow());
  }

  /// What [logout] wipes besides the credentials (the snapshot goes with
  /// the session state), captured while the providers are reachable. In
  /// demo mode it ends the demo instead.
  Future<void> Function() _sessionDataWipe() {
    final diagnostics = ref.read(diagnosticsServiceProvider);
    final reports = ref.read(reportDirectoryProvider);
    final snapshots = ref.read(deviceSnapshotKeeperProvider);
    final homes = ref.read(homeStoreProvider);
    final profileId = ref.read(applianceProfileProvider)?.profileId;
    return () async {
      if (_exitDemo()) return;
      // Also when another instance was put in use while the request ran.
      if (profileId != null) {
        unawaited(snapshots.wipe(profileId));
        unawaited(homes.wipeCache(profileId));
      }
      await diagnostics.clear();
      await DiagnosticReportSharer.deleteReports(reports);
    };
  }

  /// After `POST /users/me/change-password` the server clears
  /// `mustChangePassword`; mirror that locally without another request.
  void markPasswordChanged() {
    final current = state.value;
    if (current is AuthAuthenticated) {
      _client.session.updateUser(
        current.user.copyWith(mustChangePassword: false),
      );
    }
  }

  /// Removes the instance in use from this phone
  /// (`InstanceConnectionManager.remove`).
  ///
  /// In demo mode it only ends the demo.
  Future<void> forgetAppliance() async {
    if (_exitDemo()) return;
    final profileId = ref.read(applianceProfileProvider)?.profileId;
    if (profileId == null) return;
    await ref.read(instanceConnectionManagerProvider).remove(profileId);
  }

  /// Ends demo mode; `false` when it was not on.
  bool _exitDemo() {
    if (ref.read(demoModeProvider) == null) return false;
    ref.read(demoModeProvider.notifier).exit();
    return true;
  }
}

/// When the current 30-day session ends, or `null` when signed out. It only
/// changes with the session state (login, restore, logout, loss): rotation
/// keeps the absolute expiry.
@riverpod
DateTime? sessionExpiresAt(Ref ref) => switch (ref.watch(authSessionProvider)) {
  AsyncData(value: AuthAuthenticated()) =>
    ref.watch(giCoreClientProvider)?.session.sessionExpiresAt,
  _ => null,
};

/// The logged-in user, or `null`. Kept alive like the session it derives
/// from, since the router guard and the shared caches listen to it.
@Riverpod(keepAlive: true)
CurrentUser? currentUser(Ref ref) => switch (ref.watch(authSessionProvider)) {
  AsyncData(value: AuthAuthenticated(:final user)) => user,
  _ => null,
};
