import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/lifecycle/app_foreground.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/automations/application/automations_notifier.dart';
import 'package:gi_home/src/features/devices/application/device_repositories.dart';
import 'package:gi_home/src/features/devices/application/heating_suspension_controller.dart';
import 'package:gi_home/src/features/devices/application/rooms_notifier.dart';
import 'package:gi_home/src/features/devices/application/strategy_edit_controller.dart';
import 'package:gi_home/src/features/devices/application/switch_command_controller.dart';
import 'package:gi_home/src/features/devices/domain/heating_command_state.dart';
import 'package:gi_home/src/features/devices/domain/safety_policy.dart';
import 'package:gi_home/src/features/devices/domain/strategy_edit.dart';
import 'package:gi_home/src/features/devices/domain/switch_command_state.dart';
import 'package:gi_home/src/features/homes/application/permission_providers.dart';
import 'package:gi_home/src/features/homes/domain/home_context.dart';
import 'package:gi_home/src/features/rooms/application/room_actions.dart';
import 'package:gi_home/src/features/schedules/application/schedule_providers.dart';
import 'package:gi_home/src/features/schedules/domain/schedule_mutation_state.dart';

import '../../support/automation_fixtures.dart';
import '../../support/fake_core_adapter.dart';
import '../../support/fake_device_source.dart';
import '../../support/heating_fixtures.dart';
import '../../support/home_access.dart';
import '../../support/room_fixtures.dart';
import '../../support/schedule_fixtures.dart';
import '../../support/switch_fixtures.dart';

const deviceId = '60d5a6b9-e974-45b0-b3ee-43e264d1ec85';

final DateTime now = DateTime.utc(2026, 11, 18, 7, 41);

void main() {
  late FakeDeviceSource devices;
  late FakeCommandSource commands;
  late FakeScheduleSource schedules;

  setUp(() {
    devices = FakeDeviceSource(details: {deviceId: switchDeviceDetail()});
    // Every command that is sent fails, which is enough to see it was sent.
    commands = FakeCommandSource()..failure = const ApiFailure.unreachable();
    schedules = FakeScheduleSource({deviceId: []});
  });

  Future<ProviderContainer> deviceContainer(
    UserRole role,
    NotifierProvider<TestHomes, HomeContext> homes,
  ) async {
    final foreground = AppForeground();
    addTearDown(foreground.dispose);
    final container = ProviderContainer(
      retry: (retryCount, error) => null,
      overrides: [
        deviceReadSourceProvider.overrideWithValue(devices),
        deviceCommandSourceProvider.overrideWithValue(commands),
        scheduleSourceProvider.overrideWithValue(schedules),
        currentUserProvider.overrideWithValue(automationTestUser(role)),
        followingHomes(homes),
        appForegroundProvider.overrideWithValue(foreground),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(container.dispose);
    await container.read(devicesRepositoryProvider).fetchDevice(deviceId);
    container
      ..listen(
        switchCommandControllerProvider(deviceId, lightEntityId),
        (_, _) {},
      )
      ..listen(heatingSuspensionControllerProvider(deviceId), (_, _) {})
      ..listen(strategyEditControllerProvider(deviceId), (_, _) {})
      ..listen(scheduleMutationProvider(deviceId), (_, _) {});
    return container;
  }

  Future<void> sendSwitch(ProviderContainer c) => c
      .read(switchCommandControllerProvider(deviceId, lightEntityId).notifier)
      .submit(requestedOn: true);

  Future<void> sendSuspend(ProviderContainer c) => c
      .read(heatingSuspensionControllerProvider(deviceId).notifier)
      .submit(suspend: true);

  Future<void> sendStrategy(ProviderContainer c) {
    final detail = devices.details[deviceId]!;
    return c
        .read(strategyEditControllerProvider(deviceId).notifier)
        .submit(
          startedFrom: StrategyBaseline.of(detail),
          draft: const ControlStrategy(
            targetTemperatureCelsius: 50,
            hysteresisCelsius: 4,
            mode: ControlStrategyMode.auto,
          ),
        );
  }

  Future<void> sendSchedule(ProviderContainer c) =>
      c.read(scheduleMutationProvider(deviceId).notifier).delete('a');

  for (final scenario in accessScenarios) {
    group(scenario.name, () {
      test('switch, suspension, strategy and schedules', () async {
        devices.details[deviceId] = heatingDetail();
        final c = await deviceContainer(
          scenario.role,
          testHomesProvider(scenario.homes),
        );
        devices.details[deviceId] = heatingDetail();

        await sendSuspend(c);
        await sendStrategy(c);
        await sendSchedule(c);

        expect(commands.suspendCalls, hasLength(scenario.manage ? 1 : 0));
        expect(commands.strategyCalls, hasLength(scenario.manage ? 1 : 0));
        expect(
          schedules.calls.where((call) => call.startsWith('delete')),
          hasLength(scenario.control ? 1 : 0),
        );
        expect(c.read(canEditSchedulesProvider(deviceId)), scenario.control);
        if (!scenario.control) {
          expect(
            c.read(scheduleMutationProvider(deviceId)),
            isA<ScheduleMutationFailed>(),
          );
        }
      });

      test('a switch command', () async {
        final c = await deviceContainer(
          scenario.role,
          testHomesProvider(scenario.homes),
        );

        await sendSwitch(c);

        expect(commands.calls, hasLength(scenario.control ? 1 : 0));
        final state = c.read(
          switchCommandControllerProvider(deviceId, lightEntityId),
        );
        expect(state is SwitchLocked, !scenario.control);
      });

      test('rooms', () async {
        final core = RoomsCore();
        final client = await core.client();
        addTearDown(client.close);
        final c = ProviderContainer(
          overrides: core.overrides(
            client,
            scenario.role,
            homes: homesOverride(scenario.homes),
          ),
        );
        addTearDown(c.dispose);
        c.listen(roomActionsProvider, (_, _) {});
        await c.read(roomsProvider.notifier).refresh();
        final home = scenario.homes.activeHome;
        if (scenario.homes.support == HomeSupport.supported) {
          // The client sends a homeId only to a Core proven to have homes.
          core.adapter.routes['GET /api/v1/homes'] = (_) =>
              jsonReply(<Object?>[]);
          await client.homes();
        }
        core.adapter.requests.clear();
        final room = core.rooms.first['id']! as String;
        final actions = c.read(roomActionsProvider.notifier);

        await actions.create('Garaż');
        await actions.update(room, name: 'Inna');
        await actions.moveDevice(core.devices.first['id']! as String, room);

        expect(c.read(roomsManageAllowedProvider), scenario.manage);
        expect(c.read(roomEditAllowedProvider(null)), scenario.manage);
        expect(c.read(deviceMoveAllowedProvider(null)), scenario.manage);
        expect(core.writes, hasLength(scenario.manage ? 3 : 0));
        if (scenario.manage) {
          // Without homes none is named.
          expect(core.bodyOf('POST /api/v1/rooms'), {
            'name': 'Garaż',
            'homeId': ?home?.id,
          });
        }
      });

      test('automations', () async {
        final core = AutomationsCore([ruleJson(id: 'c1', enabled: false)]);
        final client = await core.client();
        addTearDown(client.close);
        final c = ProviderContainer(
          overrides: core.overrides(
            client,
            scenario.role,
            homes: scenario.homes,
          ),
        );
        addTearDown(c.dispose);
        c
          ..listen(automationsProvider, (_, _) {})
          ..listen(automationActionsProvider, (_, _) {});
        // Reading follows the instance role and the active home.
        final read =
            scenario.read &&
            (scenario.role == UserRole.owner ||
                scenario.role == UserRole.admin);
        expect(c.read(automationsAllowedProvider), read);
        await c.read(automationsProvider.future);
        final actions = c.read(automationActionsProvider.notifier);

        await actions.setEnabled('c1', enabled: true);
        await actions.delete('c1');

        expect(
          core.automationCalls.where((call) => !call.startsWith('GET')),
          hasLength(scenario.manage ? 2 : 0),
        );
        expect(core.automationCalls.isEmpty, !read);
      });
    });
  }

  group('revocation during a session', () {
    test('the next command is refused at send time', () async {
      devices.details[deviceId] = heatingDetail();
      final homes = testHomesProvider(activeHome(HomeRole.owner));
      final c = await deviceContainer(UserRole.admin, homes);
      await sendSuspend(c);
      expect(commands.suspendCalls, hasLength(1));

      c.read(homes.notifier).change(activeHome(HomeRole.viewer));
      await sendSuspend(c);
      await sendStrategy(c);
      await sendSchedule(c);

      expect(commands.suspendCalls, hasLength(1));
      expect(commands.strategyCalls, isEmpty);
      expect(schedules.calls, isEmpty);
      expect(
        c.read(heatingSuspensionControllerProvider(deviceId)),
        SuspensionLocked(Locked(const [LockReason.homeRoleForbids])),
      );
      expect(c.read(canEditSchedulesProvider(deviceId)), isFalse);
    });

    test('the home of the device counts, not the active one', () async {
      const mine = HomeSummary(id: testHomeId, name: 'A', role: HomeRole.owner);
      const theirs = HomeSummary(
        id: otherHomeId,
        name: 'B',
        role: HomeRole.viewer,
      );
      devices.details[deviceId] = switchDeviceDetail().copyWith(
        homeId: otherHomeId,
      );
      final c = await deviceContainer(
        UserRole.admin,
        testHomesProvider(const HomeContext.active(mine, [mine, theirs])),
      );

      await sendSwitch(c);

      expect(commands.calls, isEmpty);
      expect(c.read(deviceHomeIdProvider(deviceId)), otherHomeId);
      expect(c.read(canEditSchedulesProvider(deviceId)), isFalse);
    });

    test('the automations are read again after a change', () async {
      final core = AutomationsCore([ruleJson(id: 'c1')]);
      final client = await core.client();
      addTearDown(client.close);
      final homes = testHomesProvider(const HomeContext.noHome());
      final c = ProviderContainer(
        overrides: [
          ...core.overrides(client, UserRole.admin).skip(1),
          followingHomes(homes),
        ],
      );
      addTearDown(c.dispose);
      c.listen(automationsProvider, (_, _) {});
      expect(await c.read(automationsProvider.future), isEmpty);

      c.read(homes.notifier).change(activeHome(HomeRole.owner));
      expect(await c.read(automationsProvider.future), hasLength(1));

      c.read(homes.notifier).change(activeHome(HomeRole.viewer));
      expect(await c.read(automationsProvider.future), hasLength(1));
      expect(core.automationCalls, hasLength(2));
    });
  });

  group('AUTOMATION_NOT_FOUND', () {
    Future<AutomationWriteResult> toggle(
      AutomationsCore core,
      HomeContext homes,
    ) async {
      final client = await core.client();
      addTearDown(client.close);
      final c = ProviderContainer(
        overrides: core.overrides(client, UserRole.admin, homes: homes),
      );
      addTearDown(c.dispose);
      c
        ..listen(automationsProvider, (_, _) {})
        ..listen(automationActionsProvider, (_, _) {});
      await c.read(automationsProvider.future);
      core.writeFailure = (404, 'AUTOMATION_NOT_FOUND');
      return await c
          .read(automationActionsProvider.notifier)
          .setEnabled('c1', enabled: true);
    }

    test('older Core: the rule is gone', () async {
      final core = AutomationsCore([ruleJson(id: 'c1')]);
      expect(
        await toggle(core, const HomeContext.unsupported()),
        isA<AutomationGone>(),
      );
    });

    test('with homes, still listed: not said to be deleted', () async {
      final core = AutomationsCore([ruleJson(id: 'c1')]);
      expect(
        await toggle(core, activeHome(HomeRole.owner)),
        isA<AutomationUnavailable>(),
      );
    });

    test('with homes, no longer listed and access kept: gone', () async {
      final core = AutomationsCore([ruleJson(id: 'c1')]);
      final result = toggle(core, activeHome(HomeRole.owner));
      core.adapter.routes['PATCH /api/v1/automations/c1/enabled'] = (_) {
        core.rules.clear();
        return jsonReply(
          errorEnvelope(404, 'AUTOMATION_NOT_FOUND'),
          status: 404,
        );
      };
      expect(await result, isA<AutomationGone>());
    });
  });
}
