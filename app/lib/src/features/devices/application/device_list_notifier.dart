import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/data/fetched.dart';
import 'package:gi_home/src/core/data/polled_data.dart';
import 'package:gi_home/src/core/data/scope_key.dart';
import 'package:gi_home/src/core/polling/foreground_poller.dart';
import 'package:gi_home/src/core/polling/ref_polling.dart';
import 'package:gi_home/src/features/devices/application/device_repositories.dart';
import 'package:gi_home/src/features/devices/application/device_snapshot.dart';
import 'package:gi_home/src/features/devices/domain/freshness_policy.dart';
import 'package:gi_home/src/features/homes/application/data_scope.dart';
import 'package:gi_home/src/features/homes/application/home_context_notifier.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'device_list_notifier.g.dart';

/// `GET /devices`, polled every 30 s while Home or device details are
/// visible and the app is in the foreground (plan §11). It is the shared
/// source of status, faults, heating and dry-run flags.
///
/// Every good list is published to [lastDeviceListProvider] and saved as
/// the persistent snapshot (plan §8.3). Before the first list of a cold
/// start, that snapshot (of the same profile and user) is shown, with its
/// age; it is never written back as fresh.
///
/// A 403 stops the cadence (plan §7.5: the role may not read the list, so
/// asking again every 30 s could only fail); pull-to-refresh asks again.
@riverpod
class DeviceListNotifier extends _$DeviceListNotifier {
  ForegroundPoller? _poller;

  @override
  PolledData<List<DeviceListItem>> build() {
    final repository = ref.watch(devicesRepositoryProvider);
    final scope = ref.watch(
      dataScopeProvider.select(
        (scope) => (key: scope.key, ready: scope.ready, failure: scope.failure),
      ),
    );
    // A result of an earlier build (another repository) is never committed.
    final buildRef = ref;
    _poller = null;
    final last = repository.lastDevices;
    if (last == null) unawaited(_seedFromSnapshot(scope.key));
    if (!scope.ready) {
      final failure = scope.failure;
      if (failure == null) return PolledData(data: last, isRefreshing: true);
      // The homes could not be read: ask for them again, with the backoff of
      // every poller. An answer changes the scope and rebuilds this.
      _poller = ref.pollWhileWatched(
        interval: FreshnessPolicy.deviceList.interval,
        task: () async {
          await buildRef.read(homeContextProvider.notifier).refresh();
          if (!buildRef.mounted) return;
          final still = buildRef.read(dataScopeProvider).failure;
          if (still == null) return;
          state = state.failed(still);
          throw still;
        },
      );
      return PolledData(data: last, error: failure);
    }
    late final ForegroundPoller poller;
    poller = _poller = ref.pollWhileWatched(
      interval: FreshnessPolicy.deviceList.interval,
      onSharedFailure: (error) {
        if (buildRef.mounted) state = state.failed(error);
      },
      task: () async {
        state = state.refreshing();
        try {
          final devices = await repository.fetchDevices();
          if (buildRef.mounted) {
            state = state.succeeded(devices);
            _keep(scope.key, devices);
            // A home the user lost may list nothing instead of refusing.
            if (scope.key?.home != null && devices.value.isEmpty) {
              buildRef.read(homeContextProvider.notifier).verifyAccess();
            }
          }
        } on ForbiddenFailure catch (error) {
          if (buildRef.mounted) state = state.failed(error);
          poller.halt();
        } on Object catch (error) {
          if (buildRef.mounted) state = state.failed(error);
          rethrow;
        }
      },
    );
    return PolledData(data: last, isRefreshing: true);
  }

  void _keep(ScopeKey? scope, Fetched<List<DeviceListItem>> devices) {
    ref.read(lastDeviceListProvider.notifier).publish(devices);
    // Signed out (or in tests without a user): nothing to keep.
    if (scope == null) return;
    unawaited(ref.read(deviceSnapshotKeeperProvider).save(scope, devices));
  }

  Future<void> _seedFromSnapshot(ScopeKey? scope) async {
    if (scope == null) return;
    final buildRef = ref;
    final snapshot = await ref
        .read(deviceSnapshotKeeperProvider)
        .restore(scope);
    if (snapshot == null || !buildRef.mounted || state.hasData) return;
    state = PolledData(
      data: snapshot.devices,
      error: state.error,
      isRefreshing: state.isRefreshing,
    );
    if (ref.read(lastDeviceListProvider) == null) {
      ref.read(lastDeviceListProvider.notifier).publish(snapshot.devices);
    }
  }

  /// Pull-to-refresh and "Try again"; joins a refresh already running.
  Future<void> refresh() => _poller?.refresh() ?? Future.value();
}
