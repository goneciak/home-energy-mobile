import 'dart:async';

import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/demo/application/demo_mode.dart';
import 'package:gi_home/src/features/demo/data/demo_core.dart';
import 'package:gi_home/src/features/homes/data/home_store.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'home_store_provider.g.dart';

/// Where the home choice and the cached homes are kept: the phone, or memory
/// in demo mode, which starts in the home its user owns.
@Riverpod(keepAlive: true)
HomeStore homeStore(Ref ref) {
  final demo = ref.watch(demoModeProvider);
  if (demo == null) {
    return DeviceHomeStore(
      ref.watch(sharedPreferencesProvider),
      ref.watch(secureStorageProvider),
    );
  }
  final store = MemoryHomeStore();
  unawaited(
    store.remember(
      profileId: demo.profile.profileId,
      userId: demo.core.user['id']! as String,
      value: (homeId: DemoCore.demoHomeId, support: HomeSupport.supported),
    ),
  );
  return store;
}
