import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/app/router/route_guard.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/lifecycle/app_foreground.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/core/theme/app_theme.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/boiler/application/home_boilers.dart';
import 'package:gi_home/src/features/devices/application/device_repositories.dart';
import 'package:gi_home/src/features/home/presentation/home_screen.dart';
import 'package:gi_home/src/features/homes/domain/home_context.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/accessibility.dart';
import '../../support/boiler_fixtures.dart';
import '../../support/fake_device_source.dart';
import '../../support/fixtures.dart';
import '../../support/home_access.dart';

const _second = 'b0000000-0000-4000-8000-000000000002';

DeviceListItem _edge(String id, String name, {String? homeId}) => listedDevice({
  'id': id,
  'name': name,
  'communicationMode': 'GI_EDGE_V1',
  'heatingRelayEntityId': null,
  'homeId': homeId,
});

/// The GI Boiler shortcut on Home.
void main() {
  late FakeDeviceSource source;
  late DateTime clock;

  setUp(() {
    clock = boilerNow;
    source = FakeDeviceSource(
      deviceList: [_edge(boilerDeviceId, 'Kocioł w piwnicy')],
      details: {boilerDeviceId: boilerDetail()},
    );
  });

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(1200, 4000),
    double textScale = 1,
    Locale locale = const Locale('pl'),
    HomeContext homes = const HomeContext.unsupported(),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: AppRoutes.home,
      routes: [
        GoRoute(
          path: AppRoutes.home,
          builder: (_, _) => const HomeScreen(),
          routes: [
            GoRoute(
              path: 'devices/:id/boiler',
              builder: (_, state) =>
                  Text('BOILER ${state.pathParameters['id']}'),
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        retry: (retryCount, error) => null,
        overrides: [
          deviceReadSourceProvider.overrideWithValue(source),
          currentUserProvider.overrideWithValue(
            const CurrentUser(
              id: 'u1',
              email: 'o@example.com',
              firstName: 'Ola',
              mustChangePassword: false,
              role: UserRole.owner,
            ),
          ),
          homesOverride(homes),
          appForegroundProvider.overrideWithValue(AppForeground()),
          clockProvider.overrideWithValue(() => clock),
        ],
        child: MaterialApp.router(
          theme: AppTheme.dark(),
          locale: locale,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder tile(String id) => find.byKey(ValueKey('home-boiler-$id'));

  int asked(String id) => source.calls.where((c) => c == 'device:$id').length;

  testWidgets('a GI Boiler gets a read-only shortcut that opens its screen', (
    tester,
  ) async {
    await pump(tester);

    expect(tile(boilerDeviceId), findsOneWidget);
    expect(
      find.text('Kocioł w piwnicy · podgląd, bez sterowania z aplikacji'),
      findsOneWidget,
    );
    // No readings on the shortcut.
    expect(
      find.descendant(
        of: tile(boilerDeviceId),
        matching: find.textContaining('°C'),
      ),
      findsNothing,
    );
    await tester.tap(tile(boilerDeviceId));
    await tester.pumpAndSettle();
    expect(find.text('BOILER $boilerDeviceId'), findsOneWidget);
  });

  testWidgets('other devices get none; only GI Edge ones are asked, once', (
    tester,
  ) async {
    source
      ..deviceList = [
        _edge(boilerDeviceId, 'Czujnik'),
        listedDevice({
          'id': 'esp',
          'name': 'Lampa',
          'communicationMode': 'LEGACY_ESPHOME',
          'heatingRelayEntityId': null,
        }),
      ]
      ..details[boilerDeviceId] = boilerDetail(
        entities: [boilerEntity('sensor.temperature', 21.0)],
      );

    await pump(tester);
    await tester.pump(const Duration(minutes: 2));
    await tester.pumpAndSettle();

    expect(tile(boilerDeviceId), findsNothing);
    expect(asked(boilerDeviceId), 1);
    expect(asked('esp'), 0);
  });

  testWidgets('every boiler has its own shortcut', (tester) async {
    source
      ..deviceList = [
        _edge(boilerDeviceId, 'Kocioł A'),
        _edge(_second, 'Kocioł B'),
      ]
      ..details[_second] = boilerDetail(id: _second);

    await pump(tester);

    expect(tile(boilerDeviceId), findsOneWidget);
    expect(tile(_second), findsOneWidget);
  });

  testWidgets('a device of another home gets none', (tester) async {
    source.deviceList = [_edge(boilerDeviceId, 'Obcy', homeId: otherHomeId)];

    await pump(tester, homes: activeHome(HomeRole.owner));

    expect(tile(boilerDeviceId), findsNothing);
  });

  testWidgets('a failed look is repeated on pull-to-refresh', (tester) async {
    source.detailFailure = const ApiFailure.unreachable();
    await pump(tester);
    expect(tile(boilerDeviceId), findsNothing);
    final before = asked(boilerDeviceId);

    source.detailFailure = null;
    clock = clock.add(const Duration(seconds: 1));
    await tester.fling(find.byType(ListView).first, const Offset(0, 600), 1000);
    await tester.pumpAndSettle();

    expect(asked(boilerDeviceId), before + 1);
    expect(tile(boilerDeviceId), findsOneWidget);
  });

  testWidgets('a look that found no entities is repeated on pull-to-refresh', (
    tester,
  ) async {
    source.details[boilerDeviceId] = boilerDetail(entities: []);
    await pump(tester);
    expect(tile(boilerDeviceId), findsNothing);
    expect(asked(boilerDeviceId), 1);

    source.details[boilerDeviceId] = boilerDetail();
    clock = clock.add(const Duration(seconds: 1));
    await tester.fling(find.byType(ListView).first, const Offset(0, 600), 1000);
    await tester.pumpAndSettle();

    expect(asked(boilerDeviceId), 2);
    expect(tile(boilerDeviceId), findsOneWidget);
  });

  testWidgets('a look that found no entities is repeated after retryAfter', (
    tester,
  ) async {
    source.details[boilerDeviceId] = boilerDetail(entities: []);
    await pump(tester);
    final registry = ProviderScope.containerOf(
      tester.element(find.byType(HomeScreen)),
    ).read(giBoilerRegistryProvider.notifier);
    source.details[boilerDeviceId] = boilerDetail();

    await registry.recognise([boilerDeviceId]);
    expect(asked(boilerDeviceId), 1);

    clock = clock.add(GiBoilerRegistry.retryAfter);
    await registry.recognise([boilerDeviceId]);
    await tester.pumpAndSettle();

    expect(asked(boilerDeviceId), 2);
    expect(tile(boilerDeviceId), findsOneWidget);
  });

  testWidgets('the shortcut claims no mode of an armed, non-SHADOW boiler', (
    tester,
  ) async {
    source.details[boilerDeviceId] = boilerDetail(
      entities: [
        boilerEntity('device.mode', 'AUTO'),
        boilerEntity('diag.armed', true),
      ],
    );

    await pump(tester);

    expect(tile(boilerDeviceId), findsOneWidget);
    for (final claim in const ['obserwacji', 'tylko odczyt']) {
      expect(
        find.descendant(
          of: tile(boilerDeviceId),
          matching: find.textContaining(claim),
        ),
        findsNothing,
      );
    }
  });

  for (final locale in const [Locale('pl'), Locale('en')]) {
    testWidgets('fits 320 wide at 200% text and is accessible ($locale)', (
      tester,
    ) async {
      await pump(
        tester,
        size: const Size(960, 1704),
        textScale: 2,
        locale: locale,
      );
      await tester.scrollUntilVisible(
        tile(boilerDeviceId),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      await expectAccessibilityGuidelines(tester);
    });
  }
}
