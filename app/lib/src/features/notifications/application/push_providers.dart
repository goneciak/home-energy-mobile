import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/l10n/request_language.dart';
import 'package:gi_home/src/core/lifecycle/app_foreground.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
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
  (ref) => PushInstallStore(ref.watch(sharedPreferencesProvider)),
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
  bool _busy = false;
  NotificationPermissionStatus? _lastPermission;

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
      if (foreground.value && ref.read(currentUserProvider) != null) {
        unawaited(syncNow(checkPermissionChange: true));
      }
    }

    foreground.addListener(onForeground);
    ref.onDispose(() => foreground.removeListener(onForeground));
    return const PushRegistrationState();
  }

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
    _lastPermission = permission;

    _subs
      ..add(
        bridge.onTokenRefresh.listen((token) {
          unawaited(_registerToken(token));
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
  /// Call after login/restore and on foreground resume.
  Future<void> syncNow({
    bool requestPermissionIfUnprompted = false,
    bool checkPermissionChange = false,
  }) async {
    if (_busy) return;
    _busy = true;
    try {
      await ensureInitialized();
      final client = ref.read(giCoreClientProvider);
      final user = ref.read(currentUserProvider);
      final isDemo = ref.read(demoModeProvider) != null;
      final store = ref.read(pushInstallStoreProvider);
      final bridge = ref.read(pushMessagingBridgeProvider);
      final installId = isDemo
          ? _demoInstallId
          : await store.getOrCreateInstallId();

      if (client == null || user == null) return;

      if (isDemo) {
        if (ref.mounted) {
          state = state.copyWith(
            bridgeStatus: PushBridgeStatus.ready,
            permission: NotificationPermissionStatus.granted,
            appInstallId: installId,
          );
        }
        final demoToken = 'demo-fcm-token-$installId';
        await _registerWithRetry(client, installId, demoToken);
        return;
      }

      var permission = await bridge.getPermissionStatus();
      final wasGranted =
          _lastPermission == NotificationPermissionStatus.granted;
      _lastPermission = permission;

      if (checkPermissionChange &&
          wasGranted &&
          permission != NotificationPermissionStatus.granted) {
        // Permission revoked in OS settings (contract §2.5).
        await unregisterCurrentDevice(client: client);
        if (ref.mounted) {
          state = state.copyWith(
            permission: permission,
            syncStatus: PushSyncStatus.unregistered,
            clearError: true,
          );
        }
        return;
      }

      if (permission == NotificationPermissionStatus.notDetermined &&
          bridge.status == PushBridgeStatus.ready &&
          requestPermissionIfUnprompted &&
          !store.permissionPrompted &&
          !store.disabledByUser) {
        await store.setPermissionPrompted(true);
        permission = await bridge.requestPermission();
        _lastPermission = permission;
      }

      if (ref.mounted) {
        state = state.copyWith(permission: permission, appInstallId: installId);
      }

      if (store.disabledByUser) {
        if (ref.mounted) {
          state = state.copyWith(syncStatus: PushSyncStatus.unregistered);
        }
        return;
      }

      if (checkPermissionChange) {
        try {
          final existing = await client.pushInstallations();
          final mine = existing
              .where((i) => i.appInstallId == installId)
              .firstOrNull;
          if (mine != null && mine.invalidated) {
            await bridge.deleteToken();
          }
        } on Object {
          // Best effort: registration below will run anyway.
        }
      }

      if (permission != NotificationPermissionStatus.granted) {
        // Contract §2.5: never register token when permission is denied.
        if (ref.mounted) {
          state = state.copyWith(syncStatus: PushSyncStatus.unregistered);
        }
        return;
      }

      if (bridge.status != PushBridgeStatus.ready) {
        if (ref.mounted) {
          state = state.copyWith(syncStatus: PushSyncStatus.unregistered);
        }
        return;
      }

      final token = await bridge.getToken();
      if (token == null || token.isEmpty) {
        if (ref.mounted) {
          state = state.copyWith(
            syncStatus: PushSyncStatus.failed,
            lastError: 'NO_FCM_TOKEN',
          );
        }
        return;
      }

      await _registerWithRetry(client, installId, token);
    } finally {
      _busy = false;
    }
  }

  /// User toggled push notifications on/off for this phone in settings.
  Future<void> setEnabledForThisPhone(bool enabled) async {
    final store = ref.read(pushInstallStoreProvider);
    final bridge = ref.read(pushMessagingBridgeProvider);
    final client = ref.read(giCoreClientProvider);
    await store.setDisabledByUser(!enabled);
    if (!enabled) {
      if (client != null) {
        await unregisterCurrentDevice(client: client, deleteLocalToken: true);
      }
      return;
    }
    var permission = await bridge.getPermissionStatus();
    if (permission != NotificationPermissionStatus.granted) {
      permission = await bridge.requestPermission();
      _lastPermission = permission;
      if (ref.mounted) {
        state = state.copyWith(permission: permission);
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
    final token = await bridge.getToken();
    if (token != null && token.isNotEmpty) {
      await _registerWithRetry(client, installId, token);
    }
  }

  /// Unregisters this phone's `appInstallId` from GI Core BEFORE logout.
  /// Never throws; treats `404` as success (contract §2.4).
  Future<void> unregisterCurrentDevice({
    GiCoreClient? client,
    bool deleteLocalToken = false,
  }) async {
    final target = client ?? ref.read(giCoreClientProvider);
    final store = ref.read(pushInstallStoreProvider);
    final installId = store.installId;
    if (installId == null || target == null) return;

    try {
      await _deleteWithAuthRetry(
        target,
        installId,
      ).timeout(const Duration(seconds: 5));
    } on Object {
      // Best effort: never block logout.
    }
    if (deleteLocalToken) {
      await ref.read(pushMessagingBridgeProvider).deleteToken();
    }
    if (ref.mounted) {
      state = state.copyWith(
        syncStatus: PushSyncStatus.unregistered,
        clearError: true,
      );
    }
  }

  Future<void> _registerToken(String token) async {
    final client = ref.read(giCoreClientProvider);
    final user = ref.read(currentUserProvider);
    final store = ref.read(pushInstallStoreProvider);
    if (client == null || user == null || store.disabledByUser) {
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
      if (failure.code == GiErrorCodes.sessionRenewedActionNotRepeated) {
        await client.removePushInstallation(installId);
      }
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
