import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/devices/application/device_repositories.dart';
import 'package:gi_home/src/features/homes/application/home_management_providers.dart';
import 'package:gi_home/src/features/homes/domain/home_context.dart';
import 'package:gi_home/src/features/homes/presentation/homes_manage_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/accessibility.dart';
import '../../support/fake_device_source.dart';
import '../../support/fixtures.dart';
import '../../support/home_management_fixtures.dart';
import '../../support/test_app.dart';

const _device = 'dev-1';

/// Two homes; the user owns the first one, which is active.
HomeContext _twoHomes([HomeRole second = HomeRole.owner]) {
  const first = HomeSummary(
    id: homeA,
    name: 'Dom przy Lipowej',
    role: HomeRole.owner,
  );
  return HomeContext.active(first, [
    first,
    HomeSummary(id: 'home-b', name: 'Domek letniskowy', role: second),
  ]);
}

/// "Dom i członkowie": renaming a home and moving a device.
void main() {
  late FakeHomeManagement source;
  late FakeDeviceSource devices;
  late SpyHomes homes;

  setUp(() {
    source = FakeHomeManagement();
    devices = FakeDeviceSource(
      deviceList: [
        listedDevice({'id': _device, 'name': 'Kocioł', 'homeId': homeA}),
      ],
    );
    homes = SpyHomes(_twoHomes());
  });

  List<Override> overrides() => [
    homeManagementSourceProvider.overrideWithValue(source),
    deviceReadSourceProvider.overrideWithValue(devices),
    giCoreClientProvider.overrideWithValue(null),
    currentUserProvider.overrideWithValue(
      const CurrentUser(
        id: selfId,
        email: 'ola@example.test',
        firstName: 'Ola',
        mustChangePassword: false,
        role: UserRole.user,
      ),
    ),
    spyHomes(homes),
  ];

  Future<void> pump(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(1200, 6000)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      testScreen(const HomesManageScreen(), overrides: overrides()),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
  }

  Future<void> rename(WidgetTester tester, String name) async {
    await tapKey(tester, 'rename-home-$homeA');
    await tester.enterText(find.byKey(const ValueKey('rename-name')), name);
    await tester.pump();
    await tapKey(tester, 'rename-confirm');
  }

  Future<void> chooseMove(WidgetTester tester) async {
    await tapKey(tester, 'move-device-$_device');
    await tapKey(tester, 'move-target-home-b');
  }

  List<String> writes() => [
    for (final call in source.calls)
      if (!call.startsWith('members:')) call,
  ];

  group('rename', () {
    testWidgets('an owner renames and the homes are read again', (
      tester,
    ) async {
      await pump(tester);
      await rename(tester, '  Nowa nazwa ');

      expect(writes(), ['rename:$homeA:Nowa nazwa']);
      expect(homes.refreshes, 1);
      expect(find.text('Zmieniono nazwę domu.'), findsOneWidget);
    });

    testWidgets('an empty or too long name cannot be saved', (tester) async {
      await pump(tester);
      await tapKey(tester, 'rename-home-$homeA');
      for (final name in ['   ', 'a' * 81]) {
        await tester.enterText(find.byKey(const ValueKey('rename-name')), name);
        await tester.pump();
        expect(
          tester
              .widget<FilledButton>(
                find.byKey(const ValueKey('rename-confirm')),
              )
              .onPressed,
          isNull,
        );
        expect(find.text('Wpisz nazwę od 1 do 80 znaków.'), findsOneWidget);
      }
    });

    testWidgets('is offered only for homes the user owns', (tester) async {
      homes = SpyHomes(_twoHomes(HomeRole.member));
      await pump(tester);

      expect(find.byKey(const ValueKey('rename-home-$homeA')), findsOneWidget);
      expect(find.byKey(const ValueKey('rename-home-home-b')), findsNothing);
    });

    testWidgets('an unknown outcome says so and reads the homes again', (
      tester,
    ) async {
      source.writeFailure = const ApiFailure.timeout();
      await pump(tester);
      await rename(tester, 'X');

      expect(writes(), hasLength(1));
      expect(homes.refreshes, 1);
      expect(find.textContaining('Nie wiadomo'), findsOneWidget);
    });
  });

  group('moving a device', () {
    testWidgets('names both homes and the consequences before sending', (
      tester,
    ) async {
      await pump(tester);
      await chooseMove(tester);

      final body = find.textContaining(
        'Z domu „Dom przy Lipowej” do domu „Domek letniskowy”.',
      );
      expect(body, findsOneWidget);
      final text = tester.widget<Text>(body).data!;
      for (final consequence in [
        'pomieszczenia',
        'Automatyzacje',
        'Harmonogramy',
        'historii',
        'prognoza PV',
      ]) {
        expect(text, contains(consequence));
      }
      expect(writes(), isEmpty);

      await tapKey(tester, 'confirm-cancel');
      expect(writes(), isEmpty);
    });

    testWidgets('confirmed, it is sent once and the list is read again', (
      tester,
    ) async {
      await pump(tester);
      final reads = devices.calls.length;
      await chooseMove(tester);
      devices.deviceList = const [];
      await tapKey(tester, 'confirm-ok');

      expect(writes(), ['move:$_device:home-b']);
      expect(devices.calls.length, greaterThan(reads));
      expect(find.byKey(const ValueKey('move-device-$_device')), findsNothing);
      expect(
        find.text('Przeniesiono urządzenie Kocioł do domu Domek letniskowy.'),
        findsOneWidget,
      );
    });

    testWidgets('a refusal is shown', (tester) async {
      source.writeFailure = const ApiFailure.notFound(code: 'DEVICE_NOT_FOUND');
      await pump(tester);
      await chooseMove(tester);
      await tapKey(tester, 'confirm-ok');

      expect(find.text('Nie znaleziono urządzenia.'), findsOneWidget);
    });

    testWidgets('without a second owned home nothing is offered or asked', (
      tester,
    ) async {
      homes = SpyHomes(_twoHomes(HomeRole.member));
      await pump(tester);

      expect(find.byKey(const ValueKey('move-no-target')), findsOneWidget);
      expect(find.byKey(const ValueKey('move-device-$_device')), findsNothing);
      expect(devices.calls, isEmpty);
    });

    testWidgets('a member of the home sees no device section', (tester) async {
      homes = SpyHomes(twoHomesActive(HomeRole.member));
      await pump(tester);

      expect(find.byKey(const ValueKey('move-no-target')), findsNothing);
      expect(devices.calls, isEmpty);
    });
  });

  testWidgets('fits 320 wide at 200% text', (tester) async {
    tester.view
      ..physicalSize = const Size(960, 1704)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      testScreen(const HomesManageScreen(), overrides: overrides()),
    );
    await tester.pumpAndSettle();
    await expectAccessibilityGuidelines(tester);
    final move = find.byKey(const ValueKey('move-device-$_device'));
    await tester.scrollUntilVisible(
      move,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await chooseMove(tester);

    expect(tester.takeException(), isNull);
  });
}
