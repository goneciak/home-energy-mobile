import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/app/router/route_guard.dart';
import 'package:gi_home/src/core/data/scope_key.dart';
import 'package:gi_home/src/core/lifecycle/app_foreground.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/appliance/application/appliance_profile_notifier.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/devices/application/device_repositories.dart';
import 'package:gi_home/src/features/devices/application/switch_command_controller.dart';
import 'package:gi_home/src/features/devices/domain/switch_command_state.dart';
import 'package:gi_home/src/features/homes/application/command_guard.dart';

import '../../support/automation_fixtures.dart';
import '../../support/fake_device_source.dart';
import '../../support/home_access.dart';
import '../../support/switch_fixtures.dart';
import '../../support/test_app.dart';

void main() {
  test('scope keys differ by instance, account and home', () {
    final keys = {
      for (final instance in ['i1', 'i2'])
        for (final user in ['u1', 'u2'])
          for (final home in [null, 'h1', 'h2'])
            ScopeKey(instance: instance, user: user, home: home).snapshotKey,
    };

    expect(keys, hasLength(12));
    expect(keys.every((key) => key.startsWith('p/i')), isTrue);
  });

  group('route guard', () {
    RouteGuardState state(HomeGate homes) => RouteGuardState(
      hasProfile: true,
      applianceInitialized: true,
      session: SessionPhase.signedIn,
      mustChangePassword: false,
      homes: homes,
    );

    for (final (gate, target) in [
      (HomeGate.select, AppRoutes.selectHome),
      (HomeGate.noHome, AppRoutes.noHome),
    ]) {
      test('$gate stands before the shell and never loops', () {
        expect(resolveRedirect(state(gate), AppRoutes.home), target);
        expect(resolveRedirect(state(gate), target), isNull);
        final deep = resolveRedirect(state(gate), AppRoutes.device('d'))!;
        expect(resolveRedirect(state(gate), deep), isNull);
        expect(
          resolveRedirect(state(HomeGate.none), deep),
          AppRoutes.device('d'),
        );
        expect(resolveRedirect(state(HomeGate.none), target), AppRoutes.home);
      });
    }
  });

  test('a home change under a command in flight: it is sent once, its result '
      'is not shown and the user is told', () async {
    final detail = switchDeviceDetail();
    final deviceId = detail.id;
    final devices = FakeDeviceSource(details: {deviceId: detail});
    final answer = Completer<void>();
    final commands = FakeCommandSource()
      ..gate = answer.future
      ..failure = const ApiFailure.timeout();
    final homes = testHomesProvider(activeHome(HomeRole.owner));
    final foreground = AppForeground();
    addTearDown(foreground.dispose);
    final c = ProviderContainer(
      overrides: [
        deviceReadSourceProvider.overrideWithValue(devices),
        deviceCommandSourceProvider.overrideWithValue(commands),
        currentUserProvider.overrideWithValue(
          automationTestUser(UserRole.owner),
        ),
        followingHomes(homes),
        applianceProfileProvider.overrideWithBuild(
          (ref, notifier) => testProfile,
        ),
        appForegroundProvider.overrideWithValue(foreground),
        clockProvider.overrideWithValue(
          () => DateTime.utc(2026, 11, 18, 7, 41),
        ),
      ],
    );
    addTearDown(c.dispose);
    final provider = switchCommandControllerProvider(deviceId, lightEntityId);
    c
      ..listen(provider, (_, _) {})
      ..listen(commandGuardProvider, (_, _) {});
    await c.read(devicesRepositoryProvider).fetchDevice(deviceId);

    final sending = c.read(provider.notifier).submit(requestedOn: true);
    await Future<void>.delayed(Duration.zero);
    expect(c.read(provider), isA<SwitchSending>());
    expect(c.read(commandGuardProvider).pending, greaterThan(0));

    c.read(homes.notifier).change(activeHome(HomeRole.owner, id: otherHomeId));
    await c.pump();
    answer.complete();
    await sending;
    await c.pump();

    expect(commands.calls, hasLength(1));
    expect(c.read(provider), isA<SwitchIdle>());
    expect(c.read(commandGuardProvider), (pending: 0, abandoned: 1));
  });
}
