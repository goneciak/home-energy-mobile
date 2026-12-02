import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/app/router/route_guard.dart';
import 'package:gi_home/src/core/formatting/time_format.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/core/theme/gi_tokens.dart';
import 'package:gi_home/src/core/widgets/freshness_banner.dart';
import 'package:gi_home/src/core/widgets/permission_state.dart';
import 'package:gi_home/src/core/widgets/skeleton.dart';
import 'package:gi_home/src/core/widgets/state_views.dart';
import 'package:gi_home/src/core/widgets/status_chip.dart';
import 'package:gi_home/src/features/devices/domain/freshness_policy.dart';
import 'package:gi_home/src/features/events/application/events_providers.dart';
import 'package:gi_home/src/features/events/domain/events_data.dart';
import 'package:gi_home/src/features/events/presentation/event_labels.dart';
import 'package:gi_home/src/features/homes/application/permission_providers.dart';
import 'package:gi_home/src/features/homes/domain/permission_resolver.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// "Zdarzenia": the event journal a device reports, newest first, exactly as
/// GI Core returns it. Read only.
///
/// GI Core has no cursor: the list holds the newest N events, "show more"
/// asks for a larger N, and at the most GI Core allows the screen says that
/// older events cannot be read. Nothing is guessed about the entries beyond
/// the words for their severity and module; the raw code is always shown.
class DeviceEventsScreen extends ConsumerWidget {
  const new({required this.deviceId, super.key});

  final String deviceId;

  /// Widest the content grows on a tablet.
  static const maxContentWidth = 640.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final events = ref.watch(deviceEventsProvider(deviceId));
    final access = ref.watch(accessContextProvider);
    final homeId = ref.watch(deviceHomeIdProvider(deviceId));
    final now = ref.watch(clockProvider)();
    final notifier = ref.read(deviceEventsProvider(deviceId).notifier);

    Future<void> refresh() => notifier.refresh();
    Widget close(String target) => OutlinedButton(
      onPressed: () => context.go(target),
      child: Text(l10n.actionClose),
    );

    final data = events.data;
    final error = events.error;
    final Widget body;
    if (!access.allows(HomeOperation.readEvents, homeId: homeId)) {
      body = Center(
        child: PermissionState(action: close(AppRoutes.device(deviceId))),
      );
    } else if (data != null) {
      body = RefreshIndicator(
        onRefresh: refresh,
        child: _EventsView(
          data: data.value,
          banner: FreshnessBanner(
            fetchedAt: data.fetchedAt,
            error: error,
            isStale: FreshnessPolicy.deviceEvents.isStale(data.fetchedAt, now),
            now: now,
          ),
          loadingMore: events.isRefreshing,
          onMore: () => unawaited(notifier.loadMore()),
        ),
      );
    } else if (error is RouteAbsentFailure) {
      body = Center(
        child: EmptyState(
          icon: Icons.history_toggle_off,
          title: l10n.eventsUnsupported,
          action: close(AppRoutes.device(deviceId)),
        ),
      );
    } else if (error is NotFoundFailure) {
      body = Center(
        child: EmptyState(
          icon: Icons.search_off,
          title: l10n.deviceNotFound,
          action: close(AppRoutes.home),
        ),
      );
    } else if (error is ForbiddenFailure) {
      body = Center(
        child: PermissionState(error: error, action: close(AppRoutes.home)),
      );
    } else if (error != null) {
      body = Center(
        child: SingleChildScrollView(
          child: ErrorState(error: error, onRetry: refresh),
        ),
      );
    } else {
      body = const _EventsSkeleton();
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.eventsScreenTitle)),
      body: body,
    );
  }
}

class _EventsSkeleton extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final tokens = GiTokens.of(context);
    return Skeleton(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(tokens.gap),
        children: [
          for (var i = 0; i < 5; i++) ...[
            const SkeletonBlock.card(height: 72),
            SizedBox(height: tokens.gap / 2),
          ],
        ],
      ),
    );
  }
}

class _EventsView extends StatelessWidget {
  const new({
    required this.data,
    required this.banner,
    required this.loadingMore,
    required this.onMore,
  });

  final EventsData data;
  final Widget banner;
  final bool loadingMore;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final side = ((width - DeviceEventsScreen.maxContentWidth) / 2).clamp(
      tokens.gap,
      double.infinity,
    );
    final edge = EdgeInsets.symmetric(horizontal: side);
    final textTheme = Theme.of(context).textTheme;
    final events = data.events;
    final next = data.nextLimit;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(top: tokens.gap / 2, bottom: tokens.gap * 2),
      children: [
        Padding(
          padding: edge.add(const EdgeInsets.only(bottom: 8)),
          child: banner,
        ),
        if (events.isEmpty)
          Padding(
            padding: edge.add(EdgeInsets.only(top: tokens.gap * 2)),
            child: EmptyState(
              key: const ValueKey('events-empty'),
              icon: Icons.history_toggle_off,
              title: l10n.eventsEmptyTitle,
              body: l10n.eventsEmptyBody,
            ),
          )
        else ...[
          Padding(
            padding: edge.add(const EdgeInsets.only(bottom: 8)),
            child: Text(
              l10n.eventsShowing(events.length),
              key: const ValueKey('events-count'),
              style: textTheme.bodySmall?.copyWith(color: tokens.textMuted),
            ),
          ),
          for (final event in events)
            Padding(
              padding: edge.add(const EdgeInsets.only(bottom: 8)),
              child: _EventTile(event: event),
            ),
          if (data.mayBeTruncated)
            Padding(
              padding: edge.add(EdgeInsets.only(top: tokens.gap / 2)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    next == null
                        ? l10n.eventsTruncatedFinal(events.length)
                        : l10n.eventsMayBeMore,
                    key: const ValueKey('events-truncated'),
                    style: textTheme.bodyMedium,
                  ),
                  if (next != null) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      key: const ValueKey('events-more'),
                      onPressed: loadingMore ? null : onMore,
                      icon: const Icon(Icons.expand_more),
                      label: Text(l10n.eventsMore),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ],
    );
  }
}

/// One journal entry: severity (words and icon), the raw code, the module
/// and when GI Core received it.
class _EventTile extends StatelessWidget {
  const new({required this.event});

  final DeviceEvent event;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final severity = EventSeverity.parse(event.severity);
    final look = eventSeverityLook(l10n, severity);
    final module = eventModuleLabel(l10n, event.module);
    final received = formatDateTime(l10n, event.receivedAt);
    return Semantics(
      container: true,
      label: l10n.eventSemantics(look.label, module, event.code, received),
      child: ExcludeSemantics(
        child: DecoratedBox(
          key: ValueKey('event-${event.id}'),
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: tokens.surfaceRaised),
          ),
          child: Padding(
            padding: EdgeInsets.all(tokens.gap * 0.75),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusChip(
                      label: look.label,
                      icon: look.icon,
                      tone: look.tone,
                    ),
                    Text(module, style: textTheme.labelLarge),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  event.code,
                  style: textTheme.titleSmall?.copyWith(
                    fontFamily: 'monospace',
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${l10n.eventReceived(received)} · '
                  '${l10n.eventEntryId(event.sourceEventId)}',
                  style: textTheme.bodySmall?.copyWith(color: tokens.textMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
