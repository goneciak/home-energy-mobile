import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/lifecycle/app_foreground.dart';
import 'package:gi_home/src/core/polling/ref_polling.dart';
import 'package:gi_home/src/features/appliance/application/appliance_profile_notifier.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/demo/application/demo_mode.dart';
import 'package:gi_home/src/features/homes/application/data_scope.dart';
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
    final profile = ref.watch(applianceProfileProvider);
    final isDemo = ref.watch(demoModeProvider) != null;
    ref.watch(notificationsRefreshSignalProvider);

    if (client == null || user == null) {
      unawaited(ref.read(pushMessagingBridgeProvider).setBadgeCount(0));
      return null;
    }

    // Use SSE in LAN when available; poll every 30 s remotely or as fallback.
    final isRemote = profile?.remote != null;
    ref.onDispose(() {
      _sseCancel?.cancel();
      _sseCancel = null;
    });

    final initial = await _fetch(client);
    if (!ref.mounted || (initial == null && _sseFailed)) {
      return initial;
    }

    if (!isRemote && !isDemo && !_sseFailed) {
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
      if (foreground.value) unawaited(refresh());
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
            await refresh();
          }
        }
      } on Object {
        _sseFailed = true;
      }
    }());
  }

  Future<void> refresh() async {
    final client = ref.read(giCoreClientProvider);
    if (client == null || ref.read(currentUserProvider) == null) return;
    try {
      final next = await _fetch(client);
      if (ref.mounted) state = AsyncData(next);
    } on Object {
      // Keep the last good count on transient network failures.
    }
  }
}

/// Paginated list of notifications for the active filter & scope.
final notificationsListProvider =
    AsyncNotifierProvider<NotificationsListNotifier, NotificationsPage?>(
      NotificationsListNotifier.new,
    );

class NotificationsListNotifier extends AsyncNotifier<NotificationsPage?> {
  @override
  Future<NotificationsPage?> build() async {
    final client = ref.watch(giCoreClientProvider);
    final user = ref.watch(currentUserProvider);
    final filter = ref.watch(notificationFilterProvider);
    final scope = ref.watch(dataScopeProvider);
    ref.watch(notificationsRefreshSignalProvider);

    if (client == null || user == null) return null;
    if (!scope.ready) return null;
    try {
      return await client.notifications(
        homeId: scope.homeId,
        category: filter.category,
        severity: filter.severity,
        unreadOnly: filter.unreadOnly ? true : null,
        includeResolved: filter.includeResolved,
        limit: 30,
      );
    } on RouteAbsentFailure {
      return null;
    }
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<void> loadMore() async {
    final current = state.value;
    final cursor = current?.nextCursor;
    final client = ref.read(giCoreClientProvider);
    if (current == null || cursor == null || client == null) return;
    final filter = ref.read(notificationFilterProvider);
    final scope = ref.read(dataScopeProvider);
    final page = await client.notifications(
      homeId: scope.homeId,
      category: filter.category,
      severity: filter.severity,
      unreadOnly: filter.unreadOnly ? true : null,
      includeResolved: filter.includeResolved,
      limit: 30,
      cursor: cursor,
    );
    if (ref.mounted) {
      state = AsyncData(
        NotificationsPage(
          items: [...current.items, ...page.items],
          nextCursor: page.nextCursor,
        ),
      );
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
    final scope = ref.read(dataScopeProvider);
    final result = await client.markAllNotificationsRead(homeId: scope.homeId);
    ref.read(notificationsRefreshSignalProvider.notifier).bump();
    return result;
  }
}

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
final notificationPreferencesProvider =
    AsyncNotifierProvider<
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
final notificationOverridesProvider =
    AsyncNotifierProvider<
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
