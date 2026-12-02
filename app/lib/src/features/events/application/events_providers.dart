import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/data/fetched.dart';
import 'package:gi_home/src/core/data/polled_data.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/core/polling/foreground_poller.dart';
import 'package:gi_home/src/core/polling/ref_polling.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/devices/domain/freshness_policy.dart';
import 'package:gi_home/src/features/events/data/device_events_read_source.dart';
import 'package:gi_home/src/features/events/domain/events_data.dart';
import 'package:gi_home/src/features/homes/application/data_scope.dart';
import 'package:gi_home/src/features/homes/application/home_access_doubts.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'events_providers.g.dart';

/// The events endpoint of the saved appliance; only read once signed in,
/// i.e. when a client exists.
@Riverpod(keepAlive: true)
DeviceEventsReadSource deviceEventsReadSource(Ref ref) {
  final client = ref.watch(giCoreClientProvider);
  if (client == null) return const _Detached();
  return GiCoreDeviceEventsReadSource(
    client,
    cancelToken: ref.cancelOnDispose(),
  );
}

/// `GET /devices/:id/events`, polled every [FreshnessPolicy.deviceEvents]
/// while the events screen is visible and the app is in the foreground.
///
/// The limit starts at [DeviceEventsPaging.defaultLimit] and only grows, by
/// [loadMore], up to what GI Core allows; there is no cursor, so "more" asks
/// for the newest events again with a larger limit. A route this GI Core
/// lacks (`HTTP_404`), a missing device (404) or a refusal (403) stop the
/// polling; only an explicit [refresh] asks again.
@riverpod
class DeviceEventsNotifier extends _$DeviceEventsNotifier {
  ForegroundPoller? _poller;
  int _limit = DeviceEventsPaging.defaultLimit;

  /// Counts builds: a rebuild (another home) makes answers still on their
  /// way to the previous build stale.
  int _generation = 0;

  @override
  PolledData<EventsData> build(String deviceId) {
    final source = ref.watch(deviceEventsReadSourceProvider);
    final now = ref.read(clockProvider);
    final scope = ref.watch(
      dataScopeProvider.select(
        (scope) => (ready: scope.ready, failure: scope.failure),
      ),
    );
    _poller = null;
    final generation = ++_generation;
    _limit = DeviceEventsPaging.defaultLimit;
    if (!scope.ready) {
      // Nothing is asked before the home is known.
      return PolledData(
        error: scope.failure,
        isRefreshing: scope.failure == null,
      );
    }
    final buildRef = ref;
    bool live() => buildRef.mounted && generation == _generation;
    late final ForegroundPoller poller;
    poller = _poller = ref.pollWhileWatched(
      interval: FreshnessPolicy.deviceEvents.interval,
      onSharedFailure: (error) {
        if (live()) state = state.failed(error);
      },
      task: () async {
        state = state.refreshing();
        final limit = _limit;
        try {
          final events = await source.events(deviceId, limit: limit);
          if (live()) {
            state = state.succeeded(
              Fetched(EventsData(events: events.events, limit: limit), now()),
            );
          }
        } on RouteAbsentFailure catch (error) {
          if (live()) state = PolledData(error: error);
          poller.halt();
        } on NotFoundFailure catch (error) {
          if (live()) state = PolledData(error: error);
          poller.halt();
          _doubt(buildRef, error);
        } on ForbiddenFailure catch (error) {
          if (live()) state = state.failed(error);
          poller.halt();
          _doubt(buildRef, error);
        } on Object catch (error) {
          if (live()) state = state.failed(error);
          rethrow;
        }
      },
    );
    return const PolledData(isRefreshing: true);
  }

  /// The events were refused: the access to their home may have changed.
  static void _doubt(Ref ref, ApiFailure failure) {
    if (!ref.mounted) return;
    ref.read(homeAccessDoubtsProvider.notifier).report(failure);
  }

  /// Pull-to-refresh and "Try again"; joins a refresh already running.
  Future<void> refresh() async {
    await _poller?.refresh();
  }

  /// Asks for the next larger number of events. Does nothing at the most GI
  /// Core allows.
  Future<void> loadMore() async {
    final next = DeviceEventsPaging.nextLimit(_limit);
    if (next == null) return;
    _limit = next;
    await _poller?.refresh();
    // A run already in flight was joined and asked for the old limit.
    final shown = state.data?.value.limit;
    if (state.error == null && shown != null && shown < _limit) {
      await _poller?.refresh();
    }
  }
}

/// The source while there is no client (see `device_repositories.dart`).
final class _Detached implements DeviceEventsReadSource {
  const new();

  @override
  Object? noSuchMethod(Invocation invocation) =>
      Future<Never>.error(StateError('No appliance profile'));
}
