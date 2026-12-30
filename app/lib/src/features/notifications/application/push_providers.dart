import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/l10n/request_language.dart';
import 'package:gi_home/src/core/lifecycle/app_foreground.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/appliance/application/appliance_profile_notifier.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/demo/application/demo_mode.dart';
import 'package:gi_home/src/features/notifications/data/push_install_store.dart';
import 'package:gi_home/src/features/notifications/data/push_messaging_bridge.dart';
import 'package:gi_home/src/features/notifications/domain/notification_deep_link.dart';
import 'package:gi_home/src/features/notifications/domain/push_registration_state.dart';

/// Platform FCM bridge; overridden with [NoopPushMessagingBridge] in tests.
final pushMessagingBridgeProvider = Provider<PushMessagingBridge>((ref) {
  if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) {
    return const NoopPushMessagingBridge();
  }
  return PlatformPushMessagingBridge();
});

/// Persistent store for the stable `appInstallId` and sync flags.
final pushInstallStoreProvider = Provider<PushInstallStore>(
  (ref) => PushInstallStore(
    ref.watch(sharedPreferencesProvider),
    demo: ref.watch(demoModeProvider) != null,
  ),
);

/// Holds a deep link received while restoring/signed-out until the user enters
/// the signed-in shell.
final pendingDeepLinkProvider =
    NotifierProvider<PendingDeepLinkNotifier, PushDeepLink?>(
      PendingDeepLinkNotifier.new,
    );

class PendingDeepLinkNotifier extends Notifier<PushDeepLink?> {
  @override
  PushDeepLink? build() => null;

  // A method reads more clearly at call sites than assigning to a notifier.
  // ignore: use_setters_to_change_properties
  void set(PushDeepLink link) => state = link;

  PushDeepLink? take() {
    final current = state;
    state = null;
    return current;
  }
}

/// Foreground push banner (shown only for `CRITICAL` and `push.test` per
/// contract §7).
final foregroundPushBannerProvider =
    NotifierProvider<ForegroundPushBannerNotifier, PushMessage?>(
      ForegroundPushBannerNotifier.new,
    );

class ForegroundPushBannerNotifier extends Notifier<PushMessage?> {
  @override
  PushMessage? build() => null;

  // A method reads more clearly at call sites than assigning to a notifier.
  // ignore: use_setters_to_change_properties
  void show(PushMessage message) => state = message;

  void dismiss() => state = null;
}

/// Manages Firebase init, OS notification permissions, FCM token registration,
/// token refresh, `invalidated` checks, and best-effort unregistration BEFORE
/// logout.
final pushLifecycleProvider =
    NotifierProvider<PushLifecycleNotifier, PushRegistrationState>(
      PushLifecycleNotifier.new,
    );

class PushLifecycleNotifier extends Notifier<PushRegistrationState> {
  final List<StreamSubscription<Object?>> _subs = [];
  bool _initialized = false;
  Future<void>? _syncing;
  bool _syncRequested = false;
  bool _promptRequested = false;
  Future<bool>? _deletingToken;

  @override
  PushRegistrationState build() {
    ref.onDispose(() {
      for (final sub in _subs) {
        unawaited(sub.cancel());
      }
      _subs.clear();
    });
    final foreground = ref.watch(appForegroundProvider);
    void onForeground() {
      if (!foreground.value) return;
      if (ref.read(currentUserProvider) != null ||
          ref.read(pushInstallStoreProvider).tokenDeletionPending) {
        unawaited(syncNow());
      }
    }

    foreground.addListener(onForeground);
    ref.onDispose(() => foreground.removeListener(onForeground));
    return const PushRegistrationState();
  }

  /// Set from the start of a sign-out: nothing may register after the
  /// installation was removed.
  String? _signingOutProfile;

  /// A new sign-in may register again.
  void allowRegistration() => _signingOutProfile = null;

  static const _demoInstallId = '00000000-0000-4000-8000-00000000de00';

  Future<void> ensureInitialized() async {
    if (_initialized) return;
    _initialized = true;
    final bridge = ref.read(pushMessagingBridgeProvider);
    final isDemo = ref.read(demoModeProvider) != null;
    final store = ref.read(pushInstallStoreProvider);
    final installId = isDemo
        ? _demoInstallId
        : await store.getOrCreateInstallId();
    final bridgeStatus = await bridge.initialize();
    final permission = await bridge.getPermissionStatus();

    _subs
      ..add(
        bridge.onTokenRefresh.listen((token) {
          unawaited(_onNewToken(token));
        }),
      )
      ..add(
        bridge.onForegroundMessage.listen((msg) {
          final severity = NotificationSeverity.fromWire(
            msg.data['severity'] is String
                ? msg.data['severity']! as String
                : null,
          );
          final type = msg.data['type'];
          if (severity == NotificationSeverity.critical ||
              type == 'push.test') {
            ref.read(foregroundPushBannerProvider.notifier).show(msg);
          }
          ref.read(notificationsRefreshSignalProvider.notifier).bump();
        }),
      )
      ..add(
        bridge.onMessageOpenedApp.listen((msg) {
          ref
              .read(pendingDeepLinkProvider.notifier)
              .set(PushDeepLink.fromData(msg.data));
        }),
      )
      ..add(
        bridge.onDeepLink.listen((raw) {
          ref
              .read(pendingDeepLinkProvider.notifier)
              .set(PushDeepLink.parseUri(raw));
        }),
      );

    final initialMsg = await bridge.getInitialMessage();
    if (initialMsg != null) {
      ref
          .read(pendingDeepLinkProvider.notifier)
          .set(PushDeepLink.fromData(initialMsg.data));
    }
    final initialLink = await bridge.takeInitialDeepLink();
    if (initialLink != null && initialLink.isNotEmpty) {
      ref
          .read(pendingDeepLinkProvider.notifier)
          .set(PushDeepLink.parseUri(initialLink));
    }

    if (ref.mounted) {
      state = state.copyWith(
        bridgeStatus: bridgeStatus,
        permission: permission,
        appInstallId: installId,
      );
    }
  }

  /// Synchronizes permission status and push installation with GI Core.
  /// Call after login/restore and on foreground resume. A call made while a
  /// sync is running is carried out after it, for whatever instance and user
  /// are current by then.
  Future<void> syncNow({bool requestPermissionIfUnprompted = false}) {
    _syncRequested = true;
    _promptRequested |= requestPermissionIfUnprompted;
    return _syncing ??= _runRequestedSyncs();
  }

  Future<void> _runRequestedSyncs() async {
    try {
      while (_syncRequested && ref.mounted) {
        final prompt = _promptRequested;
        _syncRequested = false;
        _promptRequested = false;
        await _syncOnce(requestPermissionIfUnprompted: prompt);
      }
    } finally {
      _syncing = null;
    }
  }

  Future<void> _syncOnce({required bool requestPermissionIfUnprompted}) async {
    await ensureInitialized();
    if (!ref.mounted) return;
    // Before anything is registered, and also while signed out.
    final tokenClean = await retryPendingTokenDeletion();
    if (!ref.mounted) return;

    final client = ref.read(giCoreClientProvider);
    final user = ref.read(currentUserProvider);
    final isDemo = ref.read(demoModeProvider) != null;
    final store = ref.read(pushInstallStoreProvider);
    final bridge = ref.read(pushMessagingBridgeProvider);
    final profileId = ref.read(applianceProfileProvider)?.profileId;
    final installId = isDemo
        ? _demoInstallId
        : await store.getOrCreateInstallId();

    if (client == null || user == null || !ref.mounted) return;

    if (isDemo) {
      state = state.copyWith(
        bridgeStatus: PushBridgeStatus.ready,
        permission: NotificationPermissionStatus.granted,
        appInstallId: installId,
      );
      if (store.disabledByUser) {
        state = state.copyWith(syncStatus: PushSyncStatus.unregistered);
        return;
      }
      await _registerWithRetry(client, installId, 'demo-fcm-token-$installId');
      return;
    }

    var permission = await bridge.getPermissionStatus();
    if (permission == NotificationPermissionStatus.notDetermined &&
        bridge.status == PushBridgeStatus.ready &&
        requestPermissionIfUnprompted &&
        !store.permissionPrompted &&
        !store.disabledByUser) {
      await store.setPermissionPrompted(true);
      permission = await bridge.requestPermission();
    }
    if (!ref.mounted) return;
    state = state.copyWith(permission: permission, appInstallId: installId);

    if (store.disabledByUser ||
        permission == NotificationPermissionStatus.denied ||
        permission == NotificationPermissionStatus.permanentlyDenied) {
      // Contract §2.5: an installation that must not receive is removed. A
      // revocation may have restarted the app, so this does not depend on
      // having seen the permission granted before.
      await unregisterCurrentDevice(client: client);
      return;
    }

    if (permission != NotificationPermissionStatus.granted ||
        bridge.status != PushBridgeStatus.ready) {
      state = state.copyWith(syncStatus: PushSyncStatus.unregistered);
      return;
    }

    if (!tokenClean) {
      state = state.copyWith(syncStatus: PushSyncStatus.pendingRetry);
      return;
    }

    try {
      final existing = await client.pushInstallations();
      final mine = existing
          .where((i) => i.appInstallId == installId)
          .firstOrNull;
      // An instance the current token was never registered with reports an
      // older token: registering is enough, and the token others use stays.
      if (mine != null &&
          mine.invalidated &&
          ref.mounted &&
          store.tokenInstances.contains(profileId)) {
        await _deleteToken();
      }
    } on Object {
      // Best effort: registration below will run anyway.
    }
    if (!ref.mounted) return;

    final token = await bridge.getToken();
    if (!ref.mounted) return;
    if (token == null || token.isEmpty) {
      state = state.copyWith(
        syncStatus: PushSyncStatus.failed,
        lastError: 'NO_FCM_TOKEN',
      );
      return;
    }

    await _registerWithRetry(client, installId, token);
  }

  /// User toggled push notifications on/off for this phone in settings.
  Future<void> setEnabledForThisPhone(bool enabled) async {
    final store = ref.read(pushInstallStoreProvider);
    final bridge = ref.read(pushMessagingBridgeProvider);
    final client = ref.read(giCoreClientProvider);
    await store.setDisabledByUser(!enabled);
    if (!enabled) {
      // Off means off for the whole phone, so the token goes even when other
      // instances use it; they register a new one when next used.
      await unregisterCurrentDevice(
        client: client,
        deleteLocalToken: true,
        keepSharedToken: false,
      );
      return;
    }
    if (ref.read(demoModeProvider) == null) {
      var permission = await bridge.getPermissionStatus();
      if (permission != NotificationPermissionStatus.granted) {
        permission = await bridge.requestPermission();
        if (ref.mounted) {
          state = state.copyWith(permission: permission);
        }
      }
    }
    await syncNow();
  }

  /// Forces re-registration with a fresh FCM token (e.g. after
  /// `INVALID_TOKEN`).
  Future<void> reregisterFreshToken() async {
    final bridge = ref.read(pushMessagingBridgeProvider);
    final client = ref.read(giCoreClientProvider);
    final store = ref.read(pushInstallStoreProvider);
    if (client == null) return;
    final installId = await store.getOrCreateInstallId();
    if (ref.read(demoModeProvider) != null) {
      await _registerWithRetry(client, installId, 'demo-fcm-token-$installId');
      return;
    }
    if (!await _deleteToken()) {
      if (ref.mounted) {
        state = state.copyWith(syncStatus: PushSyncStatus.pendingRetry);
      }
      return;
    }
    final token = await bridge.getToken();
    if (token != null && token.isNotEmpty) {
      await _registerWithRetry(client, installId, token);
    }
  }

  /// Unregisters this phone's `appInstallId` from GI Core BEFORE logout.
  /// Never throws; treats `404` as success (contract §2.4).
  ///
  /// With [deleteLocalToken] the FCM token goes too, unless [keepSharedToken]
  /// and another saved instance with a session still sends to it. When the
  /// installation could not be removed, the token is deleted regardless, and
  /// that is retried until it succeeds.
  Future<void> unregisterCurrentDevice({
    GiCoreClient? client,
    bool deleteLocalToken = false,
    bool keepSharedToken = true,
  }) async {
    if (ref.read(demoModeProvider) != null) {
      state = state.copyWith(
        syncStatus: PushSyncStatus.unregistered,
        clearError: true,
      );
      return;
    }
    final target = client ?? ref.read(giCoreClientProvider);
    final store = ref.read(pushInstallStoreProvider);
    final installId = store.installId;
    if (installId == null) return;

    // Only calls from outside a sync pass `deleteLocalToken`; a sync must not
    // wait for itself.
    if (deleteLocalToken) {
      if (keepSharedToken) {
        _signingOutProfile = ref.read(applianceProfileProvider)?.profileId;
      }
      try {
        await _syncing?.timeout(const Duration(seconds: 5));
      } on Object {
        // A stuck sync must never block logout.
      }
    }

    var removed = false;
    if (target != null) {
      try {
        await _deleteWithAuthRetry(
          target,
          installId,
        ).timeout(const Duration(seconds: 5));
        removed = true;
      } on Object {
        // Best effort: never block logout.
      }
    }
    if (deleteLocalToken && ref.mounted) {
      if (!removed) {
        await markTokenDeletionPending();
        await retryPendingTokenDeletion();
      } else if (!keepSharedToken || !await _otherInstanceHasSession()) {
        await _deleteToken();
      }
    }
    if (ref.mounted) {
      state = state.copyWith(
        syncStatus: PushSyncStatus.unregistered,
        clearError: true,
      );
    }
  }

  /// Records that the token must be deleted before it is used again, e.g.
  /// after an instance could not be signed out.
  Future<void> markTokenDeletionPending() =>
      ref.read(pushInstallStoreProvider).setTokenDeletionPending(true);

  /// Deletes the token if that is still owed. `false` when it still is.
  Future<bool> retryPendingTokenDeletion() async {
    if (!ref.read(pushInstallStoreProvider).tokenDeletionPending) return true;
    await ref.read(pushMessagingBridgeProvider).initialize();
    if (!ref.mounted) return false;
    return await _deleteToken();
  }

  Future<bool> _deleteToken() => _deletingToken ??= _runTokenDeletion()
      .whenComplete(() => _deletingToken = null);

  Future<bool> _runTokenDeletion() async {
    final store = ref.read(pushInstallStoreProvider);
    final bridge = ref.read(pushMessagingBridgeProvider);
    // Persisted first, so a killed app still retries.
    await store.setTokenDeletionPending(true);
    final deleted = await bridge.deleteToken().timeout(
      const Duration(seconds: 5),
      onTimeout: () => false,
    );
    if (deleted) {
      await store.clearTokenInstances();
      await store.setTokenDeletionPending(false);
    }
    return deleted;
  }

  Future<bool> _otherInstanceHasSession() async {
    final current = ref.read(applianceProfileProvider)?.profileId;
    final others = [
      for (final p in ref.read(savedInstancesProvider).instances)
        if (p.profileId != current) p.profileId,
    ];
    for (final profileId in others) {
      if (!ref.mounted) return true;
      try {
        // An unreadable vault counts: it may well hold a session.
        if (await instanceVault(ref, profileId).read() is! VaultAbsent) {
          return true;
        }
      } on Object {
        return true;
      }
    }
    return false;
  }

  Future<void> _onNewToken(String token) async {
    final store = ref.read(pushInstallStoreProvider);
    // No instance has the new token yet.
    await store.clearTokenInstances();
    if (ref.mounted) await _registerToken(token);
  }

  Future<void> _registerToken(String token) async {
    if (ref.read(demoModeProvider) != null) return;
    final client = ref.read(giCoreClientProvider);
    final user = ref.read(currentUserProvider);
    final store = ref.read(pushInstallStoreProvider);
    if (client == null ||
        user == null ||
        store.disabledByUser ||
        store.tokenDeletionPending) {
      await store.setPendingSync(true);
      return;
    }
    final permission = await ref
        .read(pushMessagingBridgeProvider)
        .getPermissionStatus();
    if (permission != NotificationPermissionStatus.granted) return;
    final installId = await store.getOrCreateInstallId();
    await _registerWithRetry(client, installId, token);
  }

  Future<void> _registerWithRetry(
    GiCoreClient client,
    String installId,
    String token,
  ) async {
    final store = ref.read(pushInstallStoreProvider);
    final bridge = ref.read(pushMessagingBridgeProvider);
    final appInfo = ref.read(appInfoProvider);
    final locale = ref.read(requestLanguageProvider).call();
    final profileId = ref.read(applianceProfileProvider)?.profileId;
    if (profileId != null && profileId == _signingOutProfile) return;
    if (ref.mounted) {
      state = state.copyWith(
        syncStatus: PushSyncStatus.registering,
        appInstallId: installId,
        clearError: true,
      );
    }
    final request = RegisterPushRequest(
      appInstallId: installId,
      platform: bridge.platform,
      provider: PushProvider.fcm,
      token: token,
      appVersion: appInfo.version,
      locale: locale,
    );
    try {
      PushInstallation registered;
      try {
        registered = await client.registerPushInstallation(request);
      } on UnauthorizedFailure catch (failure) {
        if (failure.code == GiErrorCodes.sessionRenewedActionNotRepeated) {
          registered = await client.registerPushInstallation(request);
        } else {
          rethrow;
        }
      }
      final store = ref.read(pushInstallStoreProvider);
      final isDemo = ref.read(demoModeProvider) != null;
      if (isDemo) {
        if (ref.mounted) {
          state = state.copyWith(
            syncStatus: registered.invalidated
                ? PushSyncStatus.invalidated
                : PushSyncStatus.registered,
            lastSyncedAt: registered.lastSeenAt,
            clearError: true,
          );
        }
        return;
      }
      await store.setPendingSync(false);
      if (profileId != null) await store.addTokenInstance(profileId);
      if (ref.mounted) {
        state = state.copyWith(
          syncStatus: registered.invalidated
              ? PushSyncStatus.invalidated
              : PushSyncStatus.registered,
          lastSyncedAt: registered.lastSeenAt,
          clearError: true,
        );
      }
    } on RouteAbsentFailure {
      if (ref.mounted) {
        state = state.copyWith(
          syncStatus: PushSyncStatus.routeAbsent,
          clearError: true,
        );
      }
    } on ApiFailure catch (failure) {
      await store.setPendingSync(true);
      if (ref.mounted) {
        state = state.copyWith(
          syncStatus: PushSyncStatus.pendingRetry,
          lastError: failure.code,
        );
      }
    }
  }

  Future<void> _deleteWithAuthRetry(
    GiCoreClient client,
    String installId,
  ) async {
    try {
      await client.removePushInstallation(installId);
    } on UnauthorizedFailure catch (failure) {
      if (failure.code != GiErrorCodes.sessionRenewedActionNotRepeated) rethrow;
      await client.removePushInstallation(installId);
    } on RouteAbsentFailure {
      // Older Core without push endpoints.
    }
  }
}

/// Signal bumped whenever an SSE event, foreground push, or read/dismiss
/// action asks notification views and unread counters to refresh.
final notificationsRefreshSignalProvider =
    NotifierProvider<NotificationsRefreshSignal, int>(
      NotificationsRefreshSignal.new,
    );

class NotificationsRefreshSignal extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}
