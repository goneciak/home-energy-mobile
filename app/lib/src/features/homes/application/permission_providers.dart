import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/devices/application/device_repositories.dart';
import 'package:gi_home/src/features/devices/application/device_snapshot.dart';
import 'package:gi_home/src/features/homes/application/home_context_notifier.dart';
import 'package:gi_home/src/features/homes/domain/home_context.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'permission_providers.g.dart';

/// What every permission check asks: the instance role and the homes.
@Riverpod(keepAlive: true)
AccessContext accessContext(Ref ref) => AccessContext(
  instanceRole: ref.watch(currentUserProvider.select((user) => user?.role)),
  homes: ref.watch(homeContextProvider),
);

/// The home of device [deviceId], from what the app last read about it;
/// `null` when unknown or on a GI Core without homes.
@riverpod
String? deviceHomeId(Ref ref, String deviceId) {
  // A GI Core without homes has none to look up.
  final support = ref.watch(homeContextProvider.select((h) => h.support));
  if (support == HomeSupport.unsupported) return null;
  final listed = ref.watch(lastDeviceListProvider)?.value ?? const [];
  for (final device in listed) {
    if (device.id == deviceId) return device.homeId;
  }
  return ref
      .watch(devicesRepositoryProvider)
      .lastDevice(deviceId)
      ?.value
      .homeId;
}
