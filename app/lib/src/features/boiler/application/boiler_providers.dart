import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/data/fetched.dart';
import 'package:gi_home/src/core/data/polled_data.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/core/polling/foreground_poller.dart';
import 'package:gi_home/src/core/polling/ref_polling.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/boiler/data/boiler_read_source.dart';
import 'package:gi_home/src/features/devices/domain/freshness_policy.dart';
import 'package:gi_home/src/features/homes/application/data_scope.dart';
import 'package:gi_home/src/features/homes/application/home_access_doubts.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'boiler_providers.g.dart';

/// The GI Boiler endpoint of the saved appliance; only read once signed in,
/// i.e. when a client exists.
@Riverpod(keepAlive: true)
BoilerReadSource boilerReadSource(Ref ref) {
  final client = ref.watch(giCoreClientProvider);
  if (client == null) return const _Detached();
  return GiCoreBoilerReadSource(client, cancelToken: ref.cancelOnDispose());
}

/// `GET /devices/:id/boiler/config`, polled every
/// [FreshnessPolicy.boilerConfig] while the GI Boiler screen is visible and
/// the app is in the foreground. The live values come from the device
/// details poll; this adds the device-confirmed setpoint and the
/// configuration diagnostics.
///
/// A route this GI Core lacks (`HTTP_404`), a missing device (404) or a
/// refusal (403) stop the polling: the screen then shows the entities alone.
/// Only an explicit [refresh] asks again.
@riverpod
class BoilerConfigNotifier extends _$BoilerConfigNotifier {
  ForegroundPoller? _poller;

  /// Counts builds: a rebuild (another home) makes answers still on their
  /// way to the previous build stale.
  int _generation = 0;

  @override
  PolledData<BoilerConfig> build(String deviceId) {
    final source = ref.watch(boilerReadSourceProvider);
    final now = ref.read(clockProvider);
    final scope = ref.watch(
      dataScopeProvider.select(
        (scope) => (ready: scope.ready, failure: scope.failure),
      ),
    );
    _poller = null;
    final generation = ++_generation;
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
      interval: FreshnessPolicy.boilerConfig.interval,
      onSharedFailure: (error) {
        if (live()) state = state.failed(error);
      },
      task: () async {
        if (!live()) return;
        state = state.refreshing();
        try {
          final config = await source.config(deviceId);
          if (live()) state = state.succeeded(Fetched(config, now()));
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

  /// The configuration was refused: the access to its home may have changed.
  static void _doubt(Ref ref, ApiFailure failure) {
    if (!ref.mounted) return;
    ref.read(homeAccessDoubtsProvider.notifier).report(failure);
  }

  /// Pull-to-refresh and "Try again"; joins a refresh already running.
  Future<void> refresh() async {
    await _poller?.refresh();
  }
}

/// The source while there is no client (see `device_repositories.dart`).
final class _Detached implements BoilerReadSource {
  const new();

  @override
  Object? noSuchMethod(Invocation invocation) =>
      Future<Never>.error(StateError('No appliance profile'));
}
