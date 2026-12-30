import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/app/router/route_guard.dart';
import 'package:gi_home/src/core/errors/failure_messages.dart';
import 'package:gi_home/src/core/formatting/time_format.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/core/theme/gi_tokens.dart';
import 'package:gi_home/src/core/widgets/message_banner.dart';
import 'package:gi_home/src/core/widgets/state_views.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/homes/application/home_context_notifier.dart';
import 'package:gi_home/src/features/homes/domain/home_context.dart';
import 'package:gi_home/src/features/notifications/application/notifications_providers.dart';
import 'package:gi_home/src/features/notifications/domain/notification_deep_link.dart';
import 'package:gi_home/src/features/notifications/domain/notification_localization.dart';
import 'package:gi_home/src/features/notifications/presentation/notification_action.dart';
import 'package:gi_home/src/features/notifications/presentation/notification_labels.dart';
import 'package:gi_home/src/features/notifications/presentation/open_device_in_home.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Notification Center screen (`GET /api/v1/notifications`) with severity,
/// category, unread, and resolved filters, cursor pagination, mark read/unread,
/// dismiss, mark-all-read, and direct navigation to Notification Settings.
class NotificationsScreen extends ConsumerStatefulWidget {
  const new({this.initialNotificationId, super.key});

  final String? initialNotificationId;

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  /// How far back a linked notification is looked for.
  static const _maxLookupPages = 20;

  @override
  void initState() {
    super.initState();
    _openLinked();
  }

  @override
  void didUpdateWidget(NotificationsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialNotificationId != widget.initialNotificationId) {
      _openLinked();
    }
  }

  /// Shows the details of the linked notification, wherever it is: any home,
  /// any page, whatever the filters say.
  void _openLinked() {
    final id = widget.initialNotificationId;
    if (id == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final client = ref.read(giCoreClientProvider);
      if (client == null) return;
      await runNotificationAction(context, () async {
        AppNotification? found;
        String? cursor;
        for (var i = 0; i < _maxLookupPages && found == null; i++) {
          final page = await client.notifications(
            includeResolved: true,
            limit: 100,
            cursor: cursor,
          );
          found = page.items.where((n) => n.id == id).firstOrNull;
          cursor = page.nextCursor;
          if (cursor == null) break;
        }
        if (!mounted || id != widget.initialNotificationId) return;
        if (found == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.notifUnavailable)),
          );
          return;
        }
        final isEnglish = Localizations.localeOf(context).languageCode == 'en';
        await _showDetails(context, found, isEnglish);
      });
      // So that a second tap on the same notification opens it again, also
      // after it could not be shown.
      if (mounted && id == widget.initialNotificationId) {
        GoRouter.maybeOf(context)?.go(AppRoutes.notifications);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    final filter = ref.watch(notificationFilterProvider);
    final feedAsync = ref.watch(notificationsListProvider);
    final count = ref.watch(unreadNotificationsCountProvider).value;
    final now = ref.watch(clockProvider)();
    final isEnglish = Localizations.localeOf(context).languageCode == 'en';
    final homes = switch (ref.watch(homeContextProvider)) {
      HomesActive(:final homes) || HomesNeedSelection(:final homes) => homes,
      _ => const <HomeSummary>[],
    };
    // Named only when there is more than one to tell apart.
    final homeNames = {
      if (homes.length > 1)
        for (final home in homes) home.id: home.name,
    };
    NotificationsListNotifier list() =>
        ref.read(notificationsListProvider.notifier);
    void run(Future<void> Function() action) =>
        unawaited(runNotificationAction(context, action));

    Future<void> refresh() => runNotificationAction(context, () async {
      await Future.wait([
        list().refresh(),
        ref.read(unreadNotificationsCountProvider.notifier).refresh(),
      ]);
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notifCenterTitle),
        actions: [
          if ((count?.unread ?? 0) > 0)
            IconButton(
              key: const ValueKey('notif-mark-all-read'),
              icon: const Icon(Icons.done_all),
              tooltip: l10n.notifMarkAllRead,
              onPressed: () => run(() => list().markAllRead()),
            ),
          IconButton(
            key: const ValueKey('notif-open-settings'),
            icon: const Icon(Icons.tune),
            tooltip: l10n.notifSettingsTitle,
            onPressed: () =>
                unawaited(context.push(AppRoutes.notificationSettings)),
          ),
        ],
      ),
      body: Column(
        children: [
          _FilterBar(filter: filter),
          // A failed refetch keeps the list on screen and says why.
          if (feedAsync.hasError && feedAsync.hasValue)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: tokens.gap),
              child: MessageBanner(
                tone: MessageTone.warning,
                message: failureMessage(l10n, feedAsync.error!),
              ),
            ),
          Expanded(
            child: feedAsync.when(
              skipLoadingOnReload: true,
              skipError: true,
              loading: () => const LoadingView(),
              error: (error, _) => ErrorState(error: error, onRetry: refresh),
              data: (page) {
                if (page == null) {
                  return EmptyState(
                    icon: Icons.notifications_off_outlined,
                    title: l10n.notifUnsupportedTitle,
                    body: l10n.notifUnsupportedBody,
                  );
                }
                if (page.items.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: refresh,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(height: tokens.gap * 2),
                        EmptyState(
                          icon: Icons.notifications_none,
                          title: l10n.notifEmptyTitle,
                          body: l10n.notifEmptyBody,
                        ),
                      ],
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: refresh,
                  child: ListView.builder(
                    padding: EdgeInsets.all(tokens.gap),
                    itemCount:
                        page.items.length + (page.nextCursor != null ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index >= page.items.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8, bottom: 24),
                          child: OutlinedButton(
                            onPressed: () => run(() => list().loadMore()),
                            child: Text(l10n.notifLoadMore),
                          ),
                        );
                      }
                      final item = page.items[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _NotificationCard(
                          notification: item,
                          now: now,
                          isEnglish: isEnglish,
                          homeName: homeNames[item.homeId],
                          highlighted: item.id == widget.initialNotificationId,
                          onTap: () =>
                              unawaited(_openNotification(item, isEnglish)),
                          onToggleRead: () => run(
                            () => item.read
                                ? list().markUnread(item.id)
                                : list().markRead(item.id),
                          ),
                          onDismiss: () => run(() => list().dismiss(item.id)),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openNotification(AppNotification item, bool isEnglish) async {
    if (!item.read) {
      unawaited(
        runNotificationAction(
          context,
          () => ref.read(notificationsListProvider.notifier).markRead(item.id),
        ),
      );
    }
    if (item.deviceId != null) {
      await openDeviceInHome(
        context,
        homeId: item.homeId,
        deviceId: item.deviceId!,
      );
      return;
    }
    await _showDetails(context, item, isEnglish);
  }

  Future<void> _showDetails(
    BuildContext context,
    AppNotification item,
    bool isEnglish,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final l10n = context.l10n;
        final tokens = GiTokens.of(context);
        final kind = classifyNotificationType(item.type);
        final kindLabel = switch (kind) {
          NotificationKind.alarm => l10n.notifKindAlarm,
          NotificationKind.event => l10n.notifKindEvent,
          NotificationKind.general => notificationCategoryLabel(
            l10n,
            item.category,
          ),
        };
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.all(tokens.gap),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kindLabel,
                  style: TextStyle(
                    color: notificationSeverityColor(tokens, item.severity),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  localizedNotificationTitle(item, isEnglish: isEnglish),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (item.body.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(item.body),
                ],
                const SizedBox(height: 12),
                Text(
                  item.type,
                  style: GiFonts.monospace().copyWith(
                    color: tokens.textMuted,
                    fontSize: 12,
                  ),
                ),
                if (item.resolvedAt != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.notifResolvedLabel,
                    style: TextStyle(color: tokens.teal),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FilterBar extends ConsumerWidget {
  const new({required this.filter});

  final NotificationFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final notifier = ref.read(notificationFilterProvider.notifier);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          FilterChip(
            label: Text(l10n.notifFilterUnread),
            selected: filter.unreadOnly,
            onSelected: (_) => notifier.toggleUnreadOnly(),
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: Text(l10n.notifFilterResolved),
            selected: filter.includeResolved,
            onSelected: (_) => notifier.toggleIncludeResolved(),
          ),
          const SizedBox(width: 8),
          for (final severity in NotificationSeverity.known) ...[
            FilterChip(
              label: Text(notificationSeverityLabel(l10n, severity)),
              selected: filter.severity == severity,
              onSelected: (selected) =>
                  notifier.setSeverity(selected ? severity : null),
            ),
            const SizedBox(width: 8),
          ],
          for (final category in NotificationCategory.known) ...[
            FilterChip(
              label: Text(notificationCategoryLabel(l10n, category)),
              selected: filter.category == category,
              onSelected: (selected) =>
                  notifier.setCategory(selected ? category : null),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const new({
    required this.notification,
    required this.now,
    required this.isEnglish,
    required this.homeName,
    required this.highlighted,
    required this.onTap,
    required this.onToggleRead,
    required this.onDismiss,
  });

  final AppNotification notification;
  final DateTime now;
  final bool isEnglish;
  final String? homeName;
  final bool highlighted;
  final VoidCallback onTap;
  final VoidCallback onToggleRead;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    final color = notificationSeverityColor(tokens, notification.severity);
    final title = localizedNotificationTitle(
      notification,
      isEnglish: isEnglish,
    );
    final age = formatRelativeTime(l10n, notification.lastOccurredAt, now);
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radius),
        side: BorderSide(
          color: highlighted
              ? tokens.ember
              : notification.read
              ? tokens.surfaceRaised
              : color.withValues(alpha: 0.6),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(tokens.radius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                notificationSeverityIcon(notification.severity),
                color: color,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (!notification.read) ...[
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Expanded(
                          child: Text(
                            title,
                            style: TextStyle(
                              fontWeight: notification.read
                                  ? FontWeight.w400
                                  : FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (notification.body.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        notification.body,
                        style: TextStyle(color: tokens.textMuted),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(
                          notificationCategoryLabel(
                            l10n,
                            notification.category,
                          ),
                          style: TextStyle(
                            color: tokens.textMuted,
                            fontSize: 12,
                          ),
                        ),
                        if (homeName != null)
                          Text(
                            homeName!,
                            style: TextStyle(
                              color: tokens.textMuted,
                              fontSize: 12,
                            ),
                          ),
                        Text(
                          age,
                          style: TextStyle(
                            color: tokens.textMuted,
                            fontSize: 12,
                          ),
                        ),
                        if (notification.occurrenceCount > 1)
                          Text(
                            '×${notification.occurrenceCount}',
                            style: GiFonts.monospace().copyWith(
                              color: color,
                              fontSize: 12,
                            ),
                          ),
                        if (notification.isResolved)
                          Text(
                            l10n.notifResolvedLabel,
                            style: TextStyle(color: tokens.teal, fontSize: 12),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'read') onToggleRead();
                  if (value == 'dismiss') onDismiss();
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'read',
                    child: Text(
                      notification.read
                          ? l10n.notifMarkUnread
                          : l10n.notifMarkRead,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'dismiss',
                    child: Text(l10n.notifDismiss),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Convenience helper for opening deep links from widgets.
PushDeepLink parsePushLink(String raw) => PushDeepLink.parseUri(raw);
