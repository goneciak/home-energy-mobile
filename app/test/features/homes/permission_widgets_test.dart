import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/data/fetched.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/lifecycle/app_foreground.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/automations/presentation/automations_screen.dart';
import 'package:gi_home/src/features/devices/application/device_repositories.dart';
import 'package:gi_home/src/features/devices/presentation/device_detail_screen.dart';
import 'package:gi_home/src/features/home/presentation/widgets/heating_strategy_section.dart';
import 'package:gi_home/src/features/homes/domain/home_context.dart';
import 'package:gi_home/src/features/rooms/presentation/rooms_screen.dart';
import 'package:gi_home/src/features/schedules/application/schedule_providers.dart';
import 'package:gi_home/src/features/schedules/domain/schedule_clock.dart';
import 'package:gi_home/src/features/schedules/presentation/schedules_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/automation_fixtures.dart';
import '../../support/fake_device_source.dart';
import '../../support/heating_fixtures.dart';
import '../../support/home_access.dart';
import '../../support/room_fixtures.dart';
import '../../support/schedule_fixtures.dart';
import '../../support/switch_fixtures.dart';
import '../../support/test_app.dart';

const deviceId = '60d5a6b9-e974-45b0-b3ee-43e264d1ec85';

final DateTime now = DateTime.utc(2026, 11, 18, 7, 41);

void main() {
  final l10n = lookupAppLocalizations(const Locale('pl'));
  late FakeDeviceSource devices;

  setUp(() {
    devices = FakeDeviceSource(details: {deviceId: heatingDetail()});
  });

  Finder key(String value) => find.byKey(ValueKey(value));

  void tall(WidgetTester tester) {
    tester.view
      ..physicalSize = const Size(1200, 12000)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  /// The reason a screen of a Core with homes gives, if any.
  String? homeReason(AccessScenario scenario, {required bool allowed}) {
    if (allowed || scenario.homes.support == HomeSupport.unsupported) {
      return null;
    }
    // The account's own role is checked first.
    if (scenario.role == UserRole.user) return null;
    return scenario.homes.support == HomeSupport.unknown
        ? l10n.viewOnlyUnconfirmed
        : l10n.viewOnlyHomeRole;
  }

  Future<void> pumpDetail(
    WidgetTester tester,
    UserRole role,
    NotifierProvider<TestHomes, HomeContext> homes,
  ) async {
    tall(tester);
    final foreground = AppForeground();
    addTearDown(foreground.dispose);
    await tester.pumpWidget(
      testScreen(
        const DeviceDetailScreen(deviceId: deviceId),
        overrides: [
          deviceReadSourceProvider.overrideWithValue(devices),
          deviceCommandSourceProvider.overrideWithValue(FakeCommandSource()),
          currentUserProvider.overrideWithValue(automationTestUser(role)),
          followingHomes(homes),
          appForegroundProvider.overrideWithValue(foreground),
          clockProvider.overrideWithValue(() => now),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  }

  bool readsData(AccessScenario scenario) =>
      scenario.homes is! HomesLoading && scenario.homes is! HomesNone;

  for (final scenario in accessScenarios.where((s) => !readsData(s))) {
    testWidgets('${scenario.name}: nothing is offered', (tester) async {
      await pumpDetail(
        tester,
        scenario.role,
        testHomesProvider(scenario.homes),
      );

      expect(key('switch-toggle'), findsNothing);
      expect(key('heating-suspend-hold'), findsNothing);
      expect(key('strategy-edit'), findsNothing);
      await unmount(tester);
    });
  }

  for (final scenario in accessScenarios) {
    if (readsData(scenario)) {
      testWidgets('${scenario.name}: device details', (tester) async {
        await pumpDetail(
          tester,
          scenario.role,
          testHomesProvider(scenario.homes),
        );

        expect(
          key('switch-toggle'),
          scenario.control ? findsWidgets : findsNothing,
        );
        expect(
          key('heating-suspend-hold'),
          scenario.manage ? findsOneWidget : findsNothing,
        );
        expect(
          key('strategy-edit'),
          scenario.manage ? findsOneWidget : findsNothing,
        );
        expect(
          key('device-room-row'),
          scenario.manage ? findsOneWidget : findsNothing,
        );
        // On a Core with homes the panel also says when it is the account's
        // own role.
        final reason =
            scenario.role == UserRole.user &&
                scenario.homes.support != HomeSupport.unsupported
            ? l10n.lockNotOwnerAdmin
            : homeReason(scenario, allowed: scenario.manage);
        expect(
          key('view-only-notice'),
          reason == null ? findsNothing : findsOneWidget,
        );
        if (reason != null) expect(find.text(reason), findsWidgets);
        await unmount(tester);
      });
    }

    testWidgets('${scenario.name}: the heating card banner', (tester) async {
      final detail = heatingDetail(heatingSuspended: true);
      await tester.pumpWidget(
        testScreen(
          Scaffold(
            body: HeatingStrategySection(
              detail: Fetched(detail, now),
              permission: heatingPermission(
                scenario.role,
                homes: scenario.homes,
              ),
              faultLatched: false,
              now: now,
              onResume: () {},
            ),
          ),
        ),
      );

      expect(
        key('heating-resume'),
        scenario.manage ? findsOneWidget : findsNothing,
      );
      final reason = homeReason(scenario, allowed: scenario.manage);
      if (!scenario.manage) {
        expect(
          find.textContaining(reason ?? l10n.heatingSuspendedAskOwner),
          findsOneWidget,
        );
      }
    });

    if (readsData(scenario)) {
      testWidgets('${scenario.name}: schedules', (tester) async {
        await tester.pumpWidget(
          testScreen(
            const SchedulesScreen(deviceId: deviceId),
            overrides: [
              scheduleSourceProvider.overrideWithValue(
                FakeScheduleSource({
                  deviceId: [scheduleRow('a')],
                }),
              ),
              deviceReadSourceProvider.overrideWithValue(devices),
              currentUserProvider.overrideWithValue(
                automationTestUser(scenario.role),
              ),
              homesOverride(scenario.homes),
              scheduleClockProvider.overrideWithValue(
                const ScheduleClock(zone: PhoneScheduleZone()),
              ),
              clockProvider.overrideWithValue(() => now),
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(
          key('schedule-add'),
          scenario.control ? findsOneWidget : findsNothing,
        );
        expect(
          key('schedules-view-only'),
          scenario.control ? findsNothing : findsOneWidget,
        );
        if (!scenario.control) {
          final reason = homeReason(scenario, allowed: false);
          expect(find.text(reason ?? l10n.heatingViewOnlyHint), findsOneWidget);
        }
      });
    }

    if (readsData(scenario)) {
      testWidgets('${scenario.name}: rooms', (tester) async {
        tall(tester);
        final core = RoomsCore();
        final client = (await tester.runAsync(core.client))!;
        addTearDown(client.close);
        await tester.pumpWidget(
          testScreen(
            const RoomsScreen(),
            overrides: core.overrides(
              client,
              scenario.role,
              homes: homesOverride(scenario.homes),
            ),
          ),
        );
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pumpAndSettle();

        expect(
          key('rooms-add'),
          scenario.manage ? findsOneWidget : findsNothing,
        );
        expect(
          find.byIcon(Icons.edit_outlined),
          scenario.manage ? findsWidgets : findsNothing,
        );
      });
    }

    if (readsData(scenario)) {
      testWidgets('${scenario.name}: automations', (tester) async {
        tall(tester);
        final core = AutomationsCore([ruleJson(id: 'c1')]);
        final client = (await tester.runAsync(core.client))!;
        addTearDown(client.close);
        await tester.pumpWidget(
          testScreen(
            const AutomationsScreen(),
            overrides: core.overrides(
              client,
              scenario.role,
              homes: scenario.homes,
            ),
          ),
        );
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pumpAndSettle();

        final admin = scenario.role != UserRole.user;
        if (!admin || !scenario.read) {
          expect(key('automation-c1'), findsNothing);
          return;
        }
        final toggle = tester.widget<Switch>(key('automation-switch-c1'));
        final delete = tester.widget<TextButton>(key('automation-delete-c1'));
        expect(toggle.onChanged != null, scenario.manage);
        expect(delete.onPressed != null, scenario.manage);
        final reason = homeReason(scenario, allowed: scenario.manage);
        if (reason != null) expect(find.text(reason), findsOneWidget);
      });
    }
  }

  testWidgets('a downgrade during a session removes the controls', (
    tester,
  ) async {
    final homes = testHomesProvider(activeHome(HomeRole.owner));
    await pumpDetail(tester, UserRole.admin, homes);
    expect(key('heating-suspend-hold'), findsOneWidget);
    expect(key('switch-toggle'), findsWidgets);

    ProviderScope.containerOf(tester.element(find.byType(DeviceDetailScreen)))
        .read(homes.notifier)
        .change(activeHome(HomeRole.viewer));
    await tester.pump();
    await tester.pump();

    expect(key('heating-suspend-hold'), findsNothing);
    expect(key('switch-toggle'), findsNothing);
    expect(key('strategy-edit'), findsNothing);
    expect(key('device-room-row'), findsNothing);
    expect(find.text(l10n.viewOnlyHomeRole), findsWidgets);
    await unmount(tester);
  });
}
