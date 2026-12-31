import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/lifecycle/app_foreground.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/core/polling/ref_polling.dart';
import 'package:gi_home/src/features/appliance/application/appliance_profile_notifier.dart';
import 'package:gi_home/src/features/appliance/application/connection_router.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/demo/application/demo_mode.dart';
import 'package:gi_home/src/features/notifications/application/push_providers.dart';

/// Filter parameters for the Notification Center list.
final class NotificationFilter {
  const new({
    this.unreadOnly = false,
    this.includeResolved = true,
    this.severity,
    this.category,
  });

  final bool unreadOnly;
  final bool includeResolved;
  final NotificationSeverity? severity;
  final NotificationCategory? category;

  NotificationFilter copyWith({
    bool? unreadOnly,
    bool? includeResolved,
    NotificationSeverity? severity,
    bool clearSeverity = false,
    NotificationCategory? category,
    bool clearCategory = false,
  }) => NotificationFilter(
    unreadOnly: unreadOnly ?? this.unreadOnly,
    includeResolved: includeResolved ?? this.includeResolved,
    severity: clearSeverity ? null : (severity ?? this.severity),
    category: clearCategory ? null : (category ?? this.category),
  );
}

final notificationFilterProvider =
    NotifierProvider<NotificationFilterNotifier, NotificationFilter>(
      NotificationFilterNotifier.new,
    );

class NotificationFilterNotifier extends Notifier<NotificationFilter> {
  @override
  NotificationFilter build() => const NotificationFilter();

  void toggleUnreadOnly() =>
      state = state.copyWith(unreadOnly: !state.unreadOnly);

  void toggleIncludeResolved() =>
      state = state.copyWith(includeResolved: !state.includeResolved);

  void setSeverity(NotificationSeverity? severity) => state = state.copyWith(
    severity: severity,
    clearSeverity: severity == null,
  );

  void setCategory(NotificationCategory? category) => state = state.copyWith(
    category: category,
    clearCategory: category == null,
  );
}

/// Global unread count (used for the OS app icon badge and tab badge).
/// Returns `null` when signed out or when the Core lacks `/notifications`.
final unreadNotificationsCountProvider =
    AsyncNotifierProvider<
      UnreadNotificationsCountNotifier,
      UnreadNotificationsCount?
    >(UnreadNotificationsCountNotifier.new);

class UnreadNotificationsCountNotifier
    extends AsyncNotifier<UnreadNotificationsCount?> {
  CancelToken? _sseCancel;
  bool _sseFailed = false;

  @override
  Future<UnreadNotificationsCount?> build() async {
    final client = ref.watch(giCoreClientProvider);
    final user = ref.watch(currentUserProvider);
    ref.watch(applianceProfileProvider);
    final isDemo = ref.watch(demoModeProvider) != null;
    ref.watch(notificationsRefreshSignalProvider);
    // A rebuild gets a fresh chance at SSE; _fetch turns it off again.
    _sseFailed = false;

    if (client == null || user == null) {
      unawaited(ref.read(pushMessagingBridgeProvider).setBadgeCount(0));
      return null;
    }

    // Use SSE in LAN when available; poll every 30 s remotely or as fallback.
    final streams = ref.watch(homeStreamKeyProvider) != null;
    ref.onDispose(() {
      _sseCancel?.cancel();
      _sseCancel = null;
    });

    final initial = await _fetch(client);
    if (!ref.mounted || (initial == null && _sseFailed)) {
      return initial;
    }

    if (streams && !isDemo && !_sseFailed) {
      _startSse(client);
    }

    var firstPollTick = true;
    ref.pollWhileWatched(
      interval: const Duration(seconds: 30),
      task: () async {
        if (firstPollTick) {
          firstPollTick = false;
          return;
        }
        await refresh();
      },
    );

    final foreground = ref.watch(appForegroundProvider);
    void onForeground() {
      if (!foreground.value) return;
      unawaited(refresh());
      ref.invalidate(notificationsListProvider);
    }

    foreground.addListener(onForeground);
    ref.onDispose(() => foreground.removeListener(onForeground));

    return initial;
  }

  Future<UnreadNotificationsCount?> _fetch(GiCoreClient client) async {
    try {
      final count = await client.unreadNotificationsCount();
      unawaited(
        ref.read(pushMessagingBridgeProvider).setBadgeCount(count.unread),
      );
      return count;
    } on RouteAbsentFailure {
      _sseFailed = true;
      return null;
    }
  }

  void _startSse(GiCoreClient client) {
    _sseCancel?.cancel();
    final cancel = CancelToken();
    _sseCancel = cancel;
    unawaited(() async {
      try {
        await for (final event in client.watchNotificationsStream(
          cancelToken: cancel,
        )) {
          if (!ref.mounted || cancel.isCancelled) return;
          if (event.kind != NotificationStreamKind.keepalive) {
            // An update may leave the count as it was: refetch the list too.
            ref.invalidate(notificationsListProvider);
            await refresh();
          }
        }
      } on Object {
        // Cancelled by a rebuild: the stream did not fail.
        if (cancel.isCancelled) return;
        _sseFailed = true;
      }
    }());
  }

  Future<void> refresh() async {
    final client = ref.read(giCoreClientProvider);
    if (client == null || ref.read(currentUserProvider) == null) return;
    try {
      final previous = state.value;
      final next = await _fetch(client);
      if (!ref.mounted) return;
      state = AsyncData(next);
      if (next != previous) ref.invalidate(notificationsListProvider);
    } on Object {
      // Keep the last good count on transient network failures.
    }
  }
}

/// Paginated list of notifications for the active filter. It covers every
/// home the user may read, like the unread count.
final notificationsListProvider =
    AsyncNotifierProvider<NotificationsListNotifier, NotificationsPage?>(
      NotificationsListNotifier.new,
    );

class NotificationsListNotifier extends AsyncNotifier<NotificationsPage?> {
  static const _pageSize = 30;
  static const _maxPageSize = 100;

  Object? _query;
  int _depth = 0;
  int _generation = 0;
  bool _loadingMore = false;

  @override
  Future<NotificationsPage?> build() async {
    final client = ref.watch(giCoreClientProvider);
    final user = ref.watch(currentUserProvider);
    final filter = ref.watch(notificationFilterProvider);
    ref.watch(notificationsRefreshSignalProvider);
    final generation = ++_generation;

    if (client == null || user == null) return null;
    // A refetch of the same list keeps the pages already loaded.
    final query = (client, user.id, filter);
    if (query != _query) {
      _query = query;
      _depth = 0;
    }
    final depth = _depth;
    try {
      final items = <AppNotification>[];
      String? cursor;
      do {
        final page = await _page(
          client,
          filter,
          limit: (depth - items.length).clamp(_pageSize, _maxPageSize),
          cursor: cursor,
        );
        items.addAll(page.items);
        cursor = page.nextCursor;
      } while (cursor != null &&
          items.length < depth &&
          generation == _generation);
      if (generation == _generation) _depth = items.length;
      return NotificationsPage(items: items, nextCursor: cursor);
    } on RouteAbsentFailure {
      return null;
    }
  }

  Future<NotificationsPage> _page(
    GiCoreClient client,
    NotificationFilter filter, {
    required int limit,
    String? cursor,
  }) => client.notifications(
    category: filter.category,
    severity: filter.severity,
    unreadOnly: filter.unreadOnly ? true : null,
    includeResolved: filter.includeResolved,
    limit: limit,
    cursor: cursor,
  );

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<void> loadMore() async {
    final current = state.value;
    final cursor = current?.nextCursor;
    final client = ref.read(giCoreClientProvider);
    if (_loadingMore || state.isLoading) return;
    if (current == null || cursor == null || client == null) return;
    final generation = _generation;
    _loadingMore = true;
    try {
      final page = await _page(
        client,
        ref.read(notificationFilterProvider),
        limit: _pageSize,
        cursor: cursor,
      );
      // The list was rebuilt meanwhile: this page belongs to the old one.
      if (!ref.mounted || generation != _generation) return;
      final items = [...current.items, ...page.items];
      _depth = items.length;
      state = AsyncData(
        NotificationsPage(items: items, nextCursor: page.nextCursor),
      );
    } finally {
      _loadingMore = false;
    }
  }

  Future<void> markRead(String id) async {
    final client = ref.read(giCoreClientProvider);
    if (client == null) return;
    await client.markNotificationRead(id);
    ref.read(notificationsRefreshSignalProvider.notifier).bump();
  }

  Future<void> markUnread(String id) async {
    final client = ref.read(giCoreClientProvider);
    if (client == null) return;
    await client.markNotificationUnread(id);
    ref.read(notificationsRefreshSignalProvider.notifier).bump();
  }

  Future<void> dismiss(String id) async {
    final client = ref.read(giCoreClientProvider);
    if (client == null) return;
    await client.dismissNotification(id);
    ref.read(notificationsRefreshSignalProvider.notifier).bump();
  }

  Future<MarkAllReadResult?> markAllRead() async {
    final client = ref.read(giCoreClientProvider);
    if (client == null) return null;
    final result = await client.markAllNotificationsRead();
    ref.read(notificationsRefreshSignalProvider.notifier).bump();
    return result;
  }
}

/// Re-sends the phone's UTC offset for quiet hours saved with another one
/// (daylight saving or travel): GI Core applies the stored offset as is.
/// Best effort; the next launch or resume tries again.
final quietHoursOffsetSyncProvider = Provider<Future<void> Function()>(
  (ref) => () async {
    final client = ref.read(giCoreClientProvider);
    if (client == null || ref.read(currentUserProvider) == null) return;
    final offset = ref.read(clockProvider)().timeZoneOffset.inMinutes;
    try {
      final stale = [
        for (final p in await client.notificationPreferences())
          if (p.category != NotificationCategory.unknown &&
              p.quietStartMin != null &&
              p.quietEndMin != null &&
              p.utcOffsetMin != offset)
            NotificationPreferencePatch(
              category: p.category,
              utcOffsetMin: offset,
            ),
      ];
      if (stale.isEmpty) return;
      await client.updateNotificationPreferences(stale);
      if (ref.mounted) ref.invalidate(notificationPreferencesProvider);
    } on ApiFailure {
      // Offline or an older GI Core.
    }
  },
);

/// Registered push phones of the signed-in user.
final pushInstallationsProvider = FutureProvider<List<PushInstallation>>((
  ref,
) async {
  final client = ref.watch(giCoreClientProvider);
  if (client == null || ref.watch(currentUserProvider) == null) {
    return const [];
  }
  ref.watch(pushLifecycleProvider);
  try {
    return await client.pushInstallations();
  } on RouteAbsentFailure {
    return const [];
  }
});

/// Per-category notification preferences.
final AsyncNotifierProvider<
  NotificationPreferencesNotifier,
  List<NotificationPreference>
>
notificationPreferencesProvider =
    AsyncNotifierProvider.autoDispose<
      NotificationPreferencesNotifier,
      List<NotificationPreference>
    >(NotificationPreferencesNotifier.new);

class NotificationPreferencesNotifier
    extends AsyncNotifier<List<NotificationPreference>> {
  @override
  Future<List<NotificationPreference>> build() async {
    final client = ref.watch(giCoreClientProvider);
    if (client == null || ref.watch(currentUserProvider) == null) {
      return const [];
    }
    try {
      return await client.notificationPreferences();
    } on RouteAbsentFailure {
      return const [];
    }
  }

  Future<void> updatePatch(NotificationPreferencePatch patch) async {
    final client = ref.read(giCoreClientProvider);
    if (client == null) return;
    final updated = await client.updateNotificationPreferences([patch]);
    if (ref.mounted) state = AsyncData(updated);
  }
}

/// Global, per-home, and per-device notification overrides.
final AsyncNotifierProvider<
  NotificationOverridesNotifier,
  List<NotificationOverride>
>
notificationOverridesProvider =
    AsyncNotifierProvider.autoDispose<
      NotificationOverridesNotifier,
      List<NotificationOverride>
    >(NotificationOverridesNotifier.new);

class NotificationOverridesNotifier
    extends AsyncNotifier<List<NotificationOverride>> {
  @override
  Future<List<NotificationOverride>> build() async {
    final client = ref.watch(giCoreClientProvider);
    if (client == null || ref.watch(currentUserProvider) == null) {
      return const [];
    }
    try {
      return await client.notificationOverrides();
    } on RouteAbsentFailure {
      return const [];
    }
  }

  Future<void> updateOverride(NotificationOverrideInput input) async {
    final client = ref.read(giCoreClientProvider);
    if (client == null) return;
    final updated = await client.updateNotificationOverrides([input]);
    if (ref.mounted) state = AsyncData(updated);
  }
}
