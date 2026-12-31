import 'dart:async';

import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/l10n/request_language.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/account/application/account_controllers.dart';
import 'package:gi_home/src/features/account/application/account_providers.dart';
import 'package:gi_home/src/features/appliance/application/appliance_profile_notifier.dart';
import 'package:gi_home/src/features/appliance/application/connection_ladder.dart';
import 'package:gi_home/src/features/appliance/application/connection_router.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/appliance/domain/appliance_profile.dart';
import 'package:gi_home/src/features/appliance/domain/instance_parts.dart';
import 'package:gi_home/src/features/demo/application/demo_mode.dart';
import 'package:gi_home/src/features/devices/application/device_snapshot.dart';
import 'package:gi_home/src/features/diagnostics/application/diagnostic_report_sharer.dart';
import 'package:gi_home/src/features/diagnostics/application/diagnostics_providers.dart';
import 'package:gi_home/src/features/homes/application/command_guard.dart';
import 'package:gi_home/src/features/homes/application/home_access_doubts.dart';
import 'package:gi_home/src/features/homes/application/home_store_provider.dart';
import 'package:gi_home/src/features/notifications/application/push_providers.dart';
import 'package:gi_home/src/features/remote/application/remote_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'instance_connection_manager.g.dart';

/// Owns which saved GI Home is in use: one active context of profile, vault,
/// client and session at a time.
///
/// The vault and the client follow the active profile, so putting another one
/// in use closes the previous client (cancelling its requests and pollers)
/// and every provider built on it starts empty. A session refresh still
/// running is left to finish and writes only to its own instance's vault.
/// No command is ever repeated, and switching waits for commands in flight.
///
/// Inactive instances keep their sessions untouched: nothing is sent to them
/// until they are used again, except the sign-out when one is removed.
final class InstanceConnectionManager {
  new(this._ref, {this.logoutTimeout = const Duration(seconds: 10)});

  final Ref _ref;

  /// How long a removal waits for an inactive instance to sign out.
  final Duration logoutTimeout;

  /// How long connecting remotely waits for the home network.
  static const homeSearchTimeout = Duration(seconds: 8);

  /// Whether a command is waited for, so the instance should not change.
  bool get isBusy => _ref.read(commandGuardProvider).pending > 0;

  /// The saved instance [probe] reached, or `null` for a new one.
  ApplianceProfile? matching(ProbeResult probe) =>
      _ref.read(savedInstancesProvider).match(probe);

  /// Saves the appliance confirmed on the connect screen and puts it in use
  /// (see `ApplianceProfileNotifier.connect`). A GI Cloud link stays. A demo
  /// ends first. Returns `false`, changing nothing, when that would leave a
  /// command in flight or cut it off.
  Future<bool> connect(
    ProbeResult probe, {
    bool cleartextNoticeShown = false,
  }) async {
    if (_ref.read(demoModeProvider) != null) {
      _ref.read(demoModeProvider.notifier).exit();
    }
    final profiles = _ref.read(applianceProfileProvider.notifier);
    final next = profiles.connected(
      probe,
      cleartextNoticeShown: cleartextNoticeShown,
    );
    if (isBusy && _wouldRebuild(next)) return false;
    final active = _ref.read(savedInstancesProvider).activeId;
    if (active != null && active != next.profileId) _leaveActive();
    await _ref.read(savedInstancesProvider.notifier).put(next, activate: true);
    return true;
  }

  /// Like [connect], for an appliance confirmed through GI Cloud. A saved
  /// instance with its fingerprint keeps its id, so its GI Home session, and
  /// its address in the home network: GI Cloud is used when that one does not
  /// answer. [token] is stored before anything uses the new way.
  ///
  /// [cleartextNoticeShown]: the confirmation showed the cleartext notice, so
  /// an instance without an address at home gets one looked for, now and
  /// later (see [ConnectionLadder.findHome]).
  Future<bool> connectRemote(
    ProbeResult probe,
    RemoteLink link,
    CloudToken token, {
    bool cleartextNoticeShown = false,
  }) async {
    if (_ref.read(demoModeProvider) != null) {
      _ref.read(demoModeProvider.notifier).exit();
    }
    final saved = _ref.read(savedInstancesProvider);
    final known = saved.match(probe);
    final origin = probe.address.origin.toString();
    var next = known == null
        ? ApplianceProfile.fromProbe(probe)
              .copyWith(remote: link, remoteUrl: origin)
        : known.linkedRemote(link, origin).withSetup(probe.setup);
    if (cleartextNoticeShown) {
      next = next.copyWith(cleartextNoticeShown: true);
      if (!next.hasLan) next = await _withHomeAddress(next);
    }
    if (isBusy && _wouldRebuild(next)) return false;
    final changes = saved.activeId != null && saved.activeId != next.profileId;
    final instances = _ref.read(savedInstancesProvider.notifier);
    final sessions = _ref.read(remoteSessionsProvider);
    await sessions.signIn(next.profileId, link, next.remoteUrl!, token);
    if (changes) _leaveActive();
    await instances.put(next, activate: true);
    final router = _ref.read(connectionRouterProvider);
    router?.invalidate();
    unawaited(router?.reselect());
    return true;
  }

  /// [profile] with its address at home, when it answers there now.
  Future<ApplianceProfile> _withHomeAddress(ApplianceProfile profile) async {
    try {
      final found = await _ref
          .read(connectionLadderProvider)
          .findHome(profile)
          .timeout(homeSearchTimeout);
      return found == null ? profile : profile.movedTo(found.host);
    } on Object {
      // Looked for again later.
      return profile;
    }
  }

  /// Whether saving and activating [next] replaces the client in use, which
  /// cuts off its requests.
  bool _wouldRebuild(ApplianceProfile next) {
    final active = _ref.read(savedInstancesProvider).active;
    return active != null && active.connection != next.connection;
  }

  /// Puts the saved instance [profileId] in use; its stored session is
  /// restored without a new login. Returns `false` when that cannot be done
  /// now (a command in flight, demo mode, not saved).
  Future<bool> switchTo(String profileId) async {
    if (_ref.read(demoModeProvider) != null) return false;
    final saved = _ref.read(savedInstancesProvider);
    if (saved.byId(profileId) == null) return false;
    if (saved.activeId == profileId) return true;
    if (isBusy) return false;
    _leaveActive();
    await _ref.read(savedInstancesProvider.notifier).activate(profileId);
    return true;
  }

  /// Names an instance on this phone; an empty [name] goes back to the
  /// appliance's own name.
  Future<void> rename(String profileId, String name) {
    final trimmed = name.trim();
    return _ref
        .read(savedInstancesProvider.notifier)
        .change(
          profileId,
          (profile) => profile.copyWith(
            customLabel: trimmed.isEmpty || trimmed == profile.label
                ? null
                : trimmed,
          ),
        );
  }

  /// Removes [profileId] and everything stored for it: session, device
  /// snapshots, homes, counters and remembered language. It is signed out
  /// first, best effort: the one in use when its session is authenticated,
  /// another one with its stored session if it is still the same appliance
  /// and answers within [logoutTimeout]. Other instances are not touched.
  /// Removing the one in use puts the first remaining one in use. Returns
  /// `false`, changing nothing, when the one in use has a command in flight.
  Future<bool> remove(String profileId) async {
    final saved = _ref.read(savedInstancesProvider);
    final profile = saved.byId(profileId);
    if (profile == null) return true;
    final wasActive =
        saved.activeId == profileId && _ref.read(demoModeProvider) == null;
    if (wasActive && isBusy) return false;
    // Everything is captured first: the sign-out rebuilds providers.
    final instances = _ref.read(savedInstancesProvider.notifier);
    final vaults = _ref.read(instanceVaultsProvider);
    final vault = instanceVault(_ref, profileId);
    final snapshots = _ref.read(deviceSnapshotKeeperProvider);
    final homes = _ref.read(homeStoreProvider);
    final locales = _ref.read(sessionLocaleStoreProvider);
    final diagnostics = _ref.read(diagnosticsServiceProvider);
    final reports = _ref.read(reportDirectoryProvider);
    final remote = _ref.read(remoteSessionsProvider);
    final push = _ref.read(pushLifecycleProvider.notifier);
    final pushStore = _ref.read(pushInstallStoreProvider);
    // Set when the instance keeps a session that may still send pushes here.
    var stillPushing = false;
    if (wasActive) {
      final client = _ref.read(giCoreClientProvider);
      if (client != null && client.session.state is AuthAuthenticated) {
        await push.unregisterCurrentDevice(
          client: client,
          deleteLocalToken: true,
        );
        await client.logout();
      } else {
        stillPushing = await _hasStoredSession(vault);
      }
    } else {
      stillPushing = !await _signOutInactive(
        profile,
        vaults.bind(profileId, vault),
        installId: pushStore.installId,
        registered: pushStore.tokenInstances.contains(profileId),
      );
    }
    if (stillPushing && pushStore.installId != null) {
      await push.markTokenDeletionPending();
    }
    if (profile.remote != null) await remote.forget(profileId);
    // From here on a late refresh cannot store a session again.
    vaults.remove(profileId);
    try {
      await vault.clear();
    } on Object {
      // A token left behind is scoped to an id that is never used again.
    }
    // Not awaited: secure storage must never hold up leaving the session;
    // the wipe never throws.
    unawaited(snapshots.wipe(profileId));
    unawaited(homes.forget(profileId));
    await locales.clearFor(profileId);
    if (wasActive) {
      await diagnostics.clear();
      await DiagnosticReportSharer.deleteReports(reports);
      _dropPrompts();
    }
    await instances.remove(profileId);
    // Deletes the token now if possible and registers the instance in use
    // with the new one.
    if (pushStore.tokenDeletionPending) unawaited(push.syncNow());
    return true;
  }

  Future<bool> _hasStoredSession(TokenVault vault) async {
    try {
      return await vault.read() is! VaultAbsent;
    } on Object {
      return true;
    }
  }

  /// `false` when a stored session could not be ended on the server.
  /// Its push installation is removed first: a logout alone keeps it.
  Future<bool> _signOutInactive(
    ApplianceProfile profile,
    TokenVault vault, {
    required String? installId,
    required bool registered,
  }) async {
    // Without a fingerprint nothing proves who would receive the session.
    if (!profile.isInitialized) return true;
    GiCoreClient? client;
    ConnectionRouter? router;
    try {
      // With the session gone already, its installation cannot be removed.
      if (await vault.read() is! VaultPresent) return !registered;
      client = GiCoreClient.create(
        // A routed instance's own address is the logical one.
        address: profile.isRouted
            ? ApplianceAddress.parse(profile.remoteUrl!)
            : profile.address,
        vault: vault,
        clientInfo: _ref.read(clientInfoProvider),
        acceptLanguage: _ref.read(requestLanguageProvider).call,
        now: _ref.read(clockProvider),
        expectedInitializedAt: profile.initializedAt,
        httpClientAdapter: switch (profile.remote) {
          null => _ref.read(coreHttpClientAdapterProvider),
          final link => () {
            final sessions = _ref.read(remoteSessionsProvider);
            final relay = sessions.adapter(
              sessions.of(profile.profileId, link, profile.remoteUrl!),
            );
            if (!profile.isRouted) return relay;
            return RoutedAdapter(
              router = createConnectionRouter(_ref, () => profile),
              relay: relay,
              lan: _ref.read(coreHttpClientAdapterProvider),
            );
          }(),
        },
      );
      var removed = true;
      if (installId != null) {
        try {
          await _removeInstallation(client, installId).timeout(logoutTimeout);
        } on ApplianceResetFailure {
          // Another appliance answers there: nothing more is sent to it.
          rethrow;
        } on DifferentApplianceFailure {
          rethrow;
        } on Object {
          removed = false;
        }
      }
      final result = await client.logout().timeout(logoutTimeout);
      return removed && result.serverSessionEnded;
    } on Object {
      // The local wipe is what matters.
      return false;
    } finally {
      if (client != null) unawaited(client.close());
      router?.dispose();
    }
  }

  Future<void> _removeInstallation(GiCoreClient client, String id) async {
    try {
      try {
        await client.removePushInstallation(id);
      } on UnauthorizedFailure catch (failure) {
        if (failure.code != GiErrorCodes.sessionRenewedActionNotRepeated) {
          rethrow;
        }
        await client.removePushInstallation(id);
      }
    } on RouteAbsentFailure {
      // Older Core without push endpoints.
    } on ApiFailure catch (failure) {
      // Already gone (contract §2.4).
      if (failure.code != 'PUSH_INSTALLATION_NOT_FOUND') rethrow;
    }
  }

  /// What belongs to the instance in use and is not rebuilt with its client.
  void _leaveActive() {
    _ref.read(diagnosticsServiceProvider).forgetInstance();
    _dropPrompts();
  }

  void _dropPrompts() {
    _ref
      ..invalidate(accountPromptsProvider)
      ..invalidate(homeAccessDoubtsProvider);
  }
}

@Riverpod(keepAlive: true)
InstanceConnectionManager instanceConnectionManager(Ref ref) =>
    InstanceConnectionManager(ref);
