import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/config/config_providers.dart';
import 'package:gi_home/src/core/l10n/request_language.dart';
import 'package:gi_home/src/core/lifecycle/app_foreground.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/appliance/application/appliance_profile_notifier.dart';
import 'package:gi_home/src/features/appliance/application/connection_router.dart';
import 'package:gi_home/src/features/appliance/domain/appliance_profile.dart';
import 'package:gi_home/src/features/auth/data/counting_token_vault.dart';
import 'package:gi_home/src/features/auth/data/instance_vaults.dart';
import 'package:gi_home/src/features/auth/data/secure_token_vault.dart';
import 'package:gi_home/src/features/auth/data/vault_read_failures.dart';
import 'package:gi_home/src/features/demo/application/demo_mode.dart';
import 'package:gi_home/src/features/devices/application/device_snapshot.dart';
import 'package:gi_home/src/features/diagnostics/application/diagnostics_providers.dart';
import 'package:gi_home/src/features/diagnostics/application/diagnostics_service.dart';
import 'package:gi_home/src/features/homes/application/home_access_doubts.dart';
import 'package:gi_home/src/features/homes/application/home_store_provider.dart';
import 'package:gi_home/src/features/remote/application/remote_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'core_client_providers.g.dart';

/// Probes addresses typed on the connect screen and the candidates of the
/// connection ladder. Kept alive like the session that rebinds with it.
@Riverpod(keepAlive: true)
ApplianceProbe applianceProbe(Ref ref) => ApplianceProbe(
  clientInfo: ref.watch(clientInfoProvider),
  acceptLanguage: ref.watch(requestLanguageProvider).call,
  httpClientAdapter: ref.watch(coreHttpClientAdapterProvider),
  onFailure: ref.watch(diagnosticsServiceProvider).recordFailure,
);

/// A probe of the saved instance [profile] at its [ApplianceProfile.baseUrl]:
/// [applianceProbeProvider] in the home network, one through the gateway for
/// an instance reached only through GI Cloud.
ApplianceProbe probeFor(Ref ref, ApplianceProfile profile) {
  final link = profile.remote;
  if (link == null || profile.hasLan) return ref.read(applianceProbeProvider);
  final sessions = ref.read(remoteSessionsProvider);
  return ApplianceProbe(
    clientInfo: ref.read(clientInfoProvider),
    acceptLanguage: ref.read(requestLanguageProvider).call,
    httpClientAdapter: sessions.adapter(
      sessions.of(profile.profileId, link, profile.baseUrl),
    ),
    onFailure: ref.read(diagnosticsServiceProvider).recordFailure,
  );
}

/// Secure storage of the session of the instance in use. Failed reads are
/// counted across restarts; the third in a row wipes the entry (plan §7.1),
/// and each one feeds the local diagnostic counters. Demo mode keeps its
/// session in memory and never touches secure storage.
@Riverpod(keepAlive: true)
TokenVault? tokenVault(Ref ref) {
  final demo = ref.watch(demoModeProvider);
  if (demo != null) return demo.vault;
  final profileId = ref.watch(
    applianceProfileProvider.select((p) => p?.profileId),
  );
  if (profileId == null) return null;
  return deviceTokenVault(ref, profileId);
}

/// The vault of the saved instance [profileId]: [tokenVaultProvider] for
/// the one in use, else its entry in secure storage.
TokenVault instanceVault(Ref ref, String profileId) {
  final inUse = ref.read(applianceProfileProvider)?.profileId == profileId
      ? ref.read(tokenVaultProvider)
      : null;
  return inUse ?? deviceTokenVault(ref, profileId);
}

/// The secure storage vault of the saved instance [profileId].
TokenVault deviceTokenVault(Ref ref, String profileId) {
  final diagnostics = ref.read(diagnosticsServiceProvider);
  return CountingTokenVault(
    inner: SecureTokenVault(
      storage: ref.read(secureStorageProvider),
      profileId: profileId,
    ),
    failures: VaultReadFailures(
      ref.read(sharedPreferencesProvider),
      profileId: profileId,
    ),
    onUnavailable: diagnostics.recordVaultUnavailable,
  );
}

/// Orders the vault access of successive clients of one instance.
@Riverpod(keepAlive: true)
InstanceVaults instanceVaults(Ref ref) => InstanceVaults();

/// The GI Core client (and its single [AuthSessionManager]) for the saved
/// appliance; `null` without a profile.
///
/// An instance with a way in the home network and one through GI Cloud has a
/// [RoutedAdapter], which picks one per request (see [ConnectionRouter]).
///
/// It is rebuilt only when the appliance, its address or its fingerprint
/// change — never while a session is in use, so two session managers never
/// hold the same refresh cookie.
///
/// Its failures and every forced logout feed the local diagnostic counters
/// (plan §8.4); the subscription starts before `restore()` can run, so no
/// session loss is missed. Its redacted request log goes to the diagnostics
/// ring buffer in every build, and to the console in debug builds.
///
/// The fingerprint check (plan §9.3) may report that the appliance was
/// renamed (the profile follows the new name) or reset (see
/// [forgetResetAppliance]).
@Riverpod(keepAlive: true)
GiCoreClient? giCoreClient(Ref ref) {
  final connection = ref.watch(
    applianceProfileProvider.select((p) => p?.connection),
  );
  final vault = ref.watch(tokenVaultProvider);
  if (connection == null || vault == null) return null;

  final profileId = connection.profileId;
  final vaults = ref.watch(instanceVaultsProvider);
  final isDemo = ref.read(demoModeProvider) != null;
  final foreground = ref.watch(appForegroundProvider);
  final diagnostics = ref.watch(diagnosticsServiceProvider);
  final sink = httpLogSink(diagnostics, debugConsole: kDebugMode);
  final client = GiCoreClient.create(
    address: ApplianceAddress.parse(connection.baseUrl),
    vault: isDemo ? vault : vaults.bind(profileId, vault),
    clientInfo: ref.watch(clientInfoProvider),
    acceptLanguage: ref.watch(requestLanguageProvider).call,
    now: ref.watch(clockProvider),
    // A replaced client adds nothing to the diagnostics of the next one.
    log: (line) {
      if (ref.mounted) sink(line);
    },
    expectedInitializedAt: connection.initializedAt,
    // Read, not watched: a rename must not rebuild the client.
    expectedDeviceName: ref.read(applianceProfileProvider)?.deviceName,
    onApplianceRenamed: (name) {
      if (!ref.mounted) return;
      unawaited(
        ref
            .read(applianceProfileProvider.notifier)
            .applyRename(name, profileId: profileId),
      );
    },
    waitUntilForeground: foreground.untilForeground,
    httpClientAdapter: switch (connection.remote) {
      null => ref.watch(coreHttpClientAdapterProvider),
      final link => () {
        final sessions = ref.watch(remoteSessionsProvider);
        // The address is the remote one for both kinds of [link].
        final relay = sessions.adapter(
          sessions.of(profileId, link, connection.baseUrl),
        );
        return connection.routed
            ? RoutedAdapter(
                ref.watch(connectionRouterProvider)!,
                relay: relay,
                lan: ref.watch(coreHttpClientAdapterProvider),
              )
            : relay;
      }(),
    },
    // Read, not watched: toggling the flag must not rebuild the client
    // mid-session (plan §6.5 pt 4); the cache is per client, so per profile.
    etagCache: ref.read(featureFlagsProvider).conditionalGet
        ? EtagCache()
        : null,
    etagScope: ref.read(applianceProfileProvider)?.profileId ?? '',
    onFailure: (failure) {
      if (!ref.mounted) return;
      diagnostics.recordFailure(failure);
      // A refused role may mean the access to a home changed.
      if (failure.code == GiErrorCodes.forbidden) {
        ref.read(homeAccessDoubtsProvider.notifier).report(failure);
      }
      // A reset seen mid-session (a refresh before any request); a reset
      // found while restoring is handled by the session notifier as well.
      if (failure is ApplianceResetFailure) {
        unawaited(forgetResetAppliance(ref, profileId));
      }
    },
  );
  final sessionLost = client.session.states.listen((state) {
    if (state case AuthSessionLost(:final reason)) {
      diagnostics.recordSessionLost(reason);
    }
  });
  ref.onDispose(() {
    unawaited(sessionLost.cancel());
    // The next client of this instance waits for a refresh still running.
    if (!isDemo) vaults.retire(profileId, client.session.settled());
    unawaited(client.close());
  });
  return client;
}

/// The [HttpLogSink] of the GI Core client: every redacted line goes to the
/// diagnostics ring buffer, and with [debugConsole] also to the console.
HttpLogSink httpLogSink(
  DiagnosticsService diagnostics, {
  required bool debugConsole,
}) => (line) {
  diagnostics.recordHttp(line);
  if (debugConsole) debugPrint(line);
};

/// The saved instance [profileId] reports `initialized: false`: it was reset
/// (plan §9.3). Its session can no longer be valid and must not reach the
/// appliance once it is set up again, so it is wiped, and the profile loses
/// its fingerprint, which routes to the setup-required screen ("Finish
/// setup"). Other saved instances are not touched. Safe to call more than
/// once.
Future<void> forgetResetAppliance(Ref ref, String profileId) async {
  final vault = instanceVault(ref, profileId);
  final profiles = ref.read(applianceProfileProvider.notifier);
  _wipeScopedData(ref, profileId);
  if (profiles.isRemote(profileId)) {
    await ref.read(remoteSessionsProvider).signOut(profileId);
  }
  try {
    await vault.clear();
  } on Object {
    // A leftover token is rejected by the reset appliance on first use.
  }
  await profiles.markReset(profileId: profileId);
}

/// Removes what was cached for the accounts and homes of the reset
/// appliance. Best effort.
void _wipeScopedData(Ref ref, String profileId) {
  try {
    unawaited(ref.read(deviceSnapshotKeeperProvider).wipe(profileId));
    unawaited(ref.read(homeStoreProvider).forget(profileId));
  } on Object {
    // Scoped to that instance; never shown for anything else.
  }
}
