import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/boiler/domain/boiler_device.dart';
import 'package:gi_home/src/features/devices/application/device_repositories.dart';
import 'package:gi_home/src/features/devices/application/device_snapshot.dart';
import 'package:gi_home/src/features/home/application/heating_card_notifier.dart';
import 'package:gi_home/src/features/homes/application/data_scope.dart';
import 'package:gi_home/src/features/homes/application/permission_providers.dart';
import 'package:gi_home/src/features/homes/domain/permission_resolver.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'home_boilers.g.dart';

/// Which listed devices are a GI Boiler, by device id.
///
/// The device list does not tell; [isGiBoiler] needs the entities. So each
/// GI Edge device is looked at once (`GET /devices/:id`, or the details the
/// app already holds) and the verdict is kept until the home, the appliance
/// or the user changes. Nothing is polled. A look that failed, or found no
/// entities yet, is repeated after [retryAfter] or on [retry].
@Riverpod(keepAlive: true)
class GiBoilerRegistry extends _$GiBoilerRegistry {
  static const retryAfter = Duration(minutes: 5);

  final _asking = <String>{};
  final _failed = <String, DateTime>{};

  /// Counts builds: answers asked for by an earlier one are dropped.
  int _generation = 0;

  @override
  Map<String, bool> build() {
    ref
      ..watch(devicesRepositoryProvider)
      ..watch(currentUserProvider.select((user) => user?.id));
    _generation++;
    _asking.clear();
    _failed.clear();
    return const {};
  }

  /// Lets the next [recognise] repeat the looks that failed.
  void retry() => _failed.clear();

  /// Looks at those of [ids] without a verdict, one at a time.
  Future<void> recognise(List<String> ids) async {
    final generation = _generation;
    final repository = ref.read(devicesRepositoryProvider);
    final limiter = ref.read(heatingCardLimiterProvider);
    final now = ref.read(clockProvider);
    bool live() => ref.mounted && generation == _generation;
    bool due(String id) {
      if (state.containsKey(id) || _asking.contains(id)) return false;
      final failedAt = _failed[id];
      return failedAt == null || now().difference(failedAt) >= retryAfter;
    }

    final wanted = ids.where(due).toList();
    _asking.addAll(wanted);
    for (final id in wanted) {
      if (!live()) return;
      var detail = repository.lastDevice(id)?.value;
      // Held details without entities say nothing yet: ask again.
      if (detail == null || detail.entities.isEmpty) {
        try {
          detail = (await limiter.run(() => repository.fetchDevice(id))).value;
        } on Object {
          // Any failure: this device is looked at again later.
          detail = null;
        }
      }
      if (!live()) return;
      _asking.remove(id);
      if (detail == null || detail.entities.isEmpty) {
        _failed[id] = now();
      } else {
        _failed.remove(id);
        state = Map.unmodifiable({...state, id: isGiBoiler(detail)});
      }
    }
  }
}

/// The GI Boilers among the devices of the current home that the user may
/// read, by name.
@riverpod
List<DeviceListItem> homeBoilers(Ref ref) {
  final scope = ref.watch(
    dataScopeProvider.select(
      (scope) => (ready: scope.ready, homeId: scope.homeId),
    ),
  );
  final listed = ref.watch(lastDeviceListProvider)?.value ?? const [];
  final access = ref.watch(accessContextProvider);
  final candidates = [
    for (final device in listed)
      if (device.communicationMode == CommunicationMode.giEdgeV1 &&
          (scope.homeId == null || device.homeId == scope.homeId) &&
          access.allows(HomeOperation.readBoiler, homeId: device.homeId))
        device,
  ];
  final verdicts = ref.watch(giBoilerRegistryProvider);
  if (scope.ready && candidates.isNotEmpty) {
    scheduleMicrotask(() {
      if (!ref.mounted) return;
      unawaited(
        ref.read(giBoilerRegistryProvider.notifier).recognise([
          for (final device in candidates)
            if (!isPairedGiBoiler(device.model, device.communicationMode))
              device.id,
        ]),
      );
    });
  }
  return [
    for (final device in candidates)
      if (isPairedGiBoiler(device.model, device.communicationMode) ||
          (verdicts[device.id] ?? false))
        device,
  ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
}
