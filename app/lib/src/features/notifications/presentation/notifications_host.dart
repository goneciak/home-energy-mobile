import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_home/src/app/router/route_guard.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/lifecycle/app_foreground.dart';
import 'package:gi_home/src/core/theme/gi_tokens.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/notifications/application/notifications_providers.dart';
import 'package:gi_home/src/features/notifications/application/push_providers.dart';
import 'package:gi_home/src/features/notifications/domain/notification_deep_link.dart';
import 'package:gi_home/src/features/notifications/presentation/open_device_in_home.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Hosts push lifecycle sync, pending deep-link routing, and the in-app
/// foreground banner (only for `CRITICAL` and `push.test`, contract §7) inside
/// the signed-in shell.
class NotificationsHost extends ConsumerStatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<NotificationsHost> createState() => _NotificationsHostState();
}

class _NotificationsHostState extends ConsumerState<NotificationsHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final l10n = context.l10n;
      unawaited(
        ref
            .read(pushMessagingBridgeProvider)
            .ensureAndroidChannels(
              infoName: l10n.notifChannelInfoName,
              infoDesc: l10n.notifChannelInfoDesc,
              warningName: l10n.notifChannelWarningName,
              warningDesc: l10n.notifChannelWarningDesc,
              criticalName: l10n.notifChannelCriticalName,
              criticalDesc: l10n.notifChannelCriticalDesc,
            ),
      );
      unawaited(
        ref
            .read(pushLifecycleProvider.notifier)
            .syncNow(requestPermissionIfUnprompted: true),
      );
      _consumePendingDeepLink();
      _syncQuietHoursOffset();
      // Saved for dispose, where ref is no longer usable.
      _foreground = ref.read(appForegroundProvider);
      _foreground?.addListener(_onForeground);
    });
  }

  AppForeground? _foreground;

  void _onForeground() {
    if (_foreground?.value ?? false) _syncQuietHoursOffset();
  }

  void _syncQuietHoursOffset() =>
      unawaited(ref.read(quietHoursOffsetSyncProvider)());

  @override
  void dispose() {
    _foreground?.removeListener(_onForeground);
    super.dispose();
  }

  void _consumePendingDeepLink() {
    final link = ref.read(pendingDeepLinkProvider.notifier).take();
    if (link == null || !mounted) return;
    unawaited(_handleDeepLink(link));
  }

  Future<void> _handleDeepLink(PushDeepLink link) async {
    final notificationId = link.notificationId;
    if (notificationId != null) {
      final client = ref.read(giCoreClientProvider);
      if (client != null) {
        unawaited(
          client.markNotificationRead(notificationId).then<void>((_) {
            if (mounted) {
              ref.read(notificationsRefreshSignalProvider.notifier).bump();
            }
          }, onError: (Object _) {}),
        );
      }
    }
    if (!mounted) return;
    switch (link) {
      case DevicePushDeepLink(:final homeId, :final deviceId):
        await openDeviceInHome(context, homeId: homeId, deviceId: deviceId);
      case NotificationDetailDeepLink(:final targetNotificationId):
        context.go(AppRoutes.notificationDetail(targetNotificationId));
      case NotificationSettingsDeepLink():
        unawaited(context.push(AppRoutes.notificationSettings));
      case NotificationsListDeepLink():
        context.go(AppRoutes.notifications);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<PushDeepLink?>(pendingDeepLinkProvider, (_, next) {
      if (next != null) _consumePendingDeepLink();
    });
    // Keeps the count, the app icon badge and SSE live on every tab.
    ref.listen(unreadNotificationsCountProvider, (_, _) {});
    final banner = ref.watch(foregroundPushBannerProvider);
    final tokens = GiTokens.of(context);
    final l10n = context.l10n;
    final isTest = banner?.data['type'] == 'push.test';
    final accent = isTest ? tokens.teal : tokens.danger;

    return Column(
      children: [
        if (banner != null)
          Semantics(
            liveRegion: true,
            child: Material(
              color: accent.withValues(alpha: 0.16),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isTest
                            ? Icons.notifications_active_outlined
                            : Icons.error_outline,
                        color: accent,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          banner.title ??
                              (isTest
                                  ? l10n.notifTestPushReceived
                                  : l10n.notifSeverityCritical),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: tokens.text),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          final msg = banner;
                          ref
                              .read(foregroundPushBannerProvider.notifier)
                              .dismiss();
                          unawaited(
                            _handleDeepLink(PushDeepLink.fromData(msg.data)),
                          );
                        },
                        child: Text(l10n.notifActionOpen),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: l10n.actionClose,
                        onPressed: () => ref
                            .read(foregroundPushBannerProvider.notifier)
                            .dismiss(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        Expanded(child: widget.child),
      ],
    );
  }
}
