@Tags(['golden'])
library;

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_home/src/features/appliance/application/appliance_profile_notifier.dart';
import 'package:gi_home/src/features/appliance/domain/instance_registry.dart';
import 'package:gi_home/src/features/appliance/presentation/instances_screen.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';

import '../support/golden.dart';
import '../support/test_app.dart';

class _Saved extends SavedInstances {
  @override
  InstanceRegistry build() => InstanceRegistry(
    instances: [
      testProfile,
      testProfile.copyWith(
        profileId: 'fedcba9876543210fedcba9876543210',
        label: 'GI Home',
        customLabel: 'Domek na działce',
        baseUrl: 'http://192.168.1.30',
        hosts: ['http://192.168.1.30'],
      ),
      testProfile.copyWith(
        profileId: 'cccccccccccccccccccccccccccccccc',
        label: 'gi-home-2.local',
        baseUrl: 'http://gi-home-2.local',
        hosts: ['http://gi-home-2.local'],
        initializedAt: null,
      ),
    ],
  );
}

/// "Moje GI Home": the saved appliances, one in use, one not set up.
void main() {
  List<Override> overrides() => [
    savedInstancesProvider.overrideWith(_Saved.new),
    currentUserProvider.overrideWithValue(null),
  ];

  screenGoldens(
    'Instances: the saved appliances',
    fileName: 'instances_list',
    screen: InstancesScreen.new,
    overrides: overrides,
  );
}
