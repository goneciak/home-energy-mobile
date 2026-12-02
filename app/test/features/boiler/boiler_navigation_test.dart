import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/app/router/route_guard.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/lifecycle/app_foreground.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/core/theme/app_theme.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/boiler/application/boiler_providers.dart';
import 'package:gi_home/src/features/boiler/presentation/boiler_screen.dart';
import 'package:gi_home/src/features/devices/application/device_repositories.dart';
import 'package:gi_home/src/features/devices/presentation/device_detail_screen.dart';
import 'package:gi_home/src/features/homes/domain/home_context.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/boiler_fixtures.dart';
import '../../support/fake_device_source.dart';
import '../../support/home_access.dart';

/// The routes to and from the GI Boiler screen.
void main() {
  late FakeDeviceSource devices;
  late FakeBoilerSource boiler;
  late GoRouter router;

  setUp(() {
    devices = FakeDeviceSource(details: {boilerDeviceId: boilerDetail()});
    boiler = FakeBoilerSource(result: boilerConfig());
  });

  Future<void> pump(
    WidgetTester tester,
    String initial, {
    HomeContext homes = const HomeContext.unsupported(),
  }) async {
    tester.view
      ..physicalSize = const Size(1200, 9000)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    router = GoRouter(
      initialLocation: initial,
      routes: [
        GoRoute(
          path: AppRoutes.home,
          builder: (_, _) => const Text('HOME-SCREEN'),
          routes: [
            GoRoute(
              path: 'devices/:id',
              builder: (_, state) =>
                  DeviceDetailScreen(deviceId: state.pathParameters['id']!),
              routes: [
                GoRoute(
                  path: 'boiler',
                  builder: (_, state) =>
                      BoilerScreen(deviceId: state.pathParameters['id']!),
                ),
              ],
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        retry: (retryCount, error) => null,
        overrides: [
          deviceReadSourceProvider.overrideWithValue(devices),
          boilerReadSourceProvider.overrideWithValue(boiler),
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
          clockProvider.overrideWithValue(() => boilerNow),
        ],
        child: MaterialApp.router(
          theme: AppTheme.dark(),
          locale: const Locale('pl'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  test('the route is nested under the device', () {
    expect(AppRoutes.deviceBoiler('abc'), '/home/devices/abc/boiler');
  });

  testWidgets('device details offer the boiler view and open it', (
    tester,
  ) async {
    await pump(tester, AppRoutes.device(boilerDeviceId));

    final entry = find.byKey(const ValueKey('device-boiler'));
    expect(entry, findsOneWidget);
    // The entry says nothing about the mode: the outputs may be armed.
    expect(find.text('Podgląd, tylko odczyt'), findsOneWidget);
    expect(find.textContaining('obserwacji'), findsNothing);
    await tester.tap(entry);
    await tester.pump();
    await tester.pump();

    expect(find.byType(BoilerScreen), findsOneWidget);
    expect(find.text('Tylko odczyt'), findsOneWidget);
  });

  testWidgets('other devices do not offer it', (tester) async {
    devices.details[boilerDeviceId] = boilerDetail(entities: const []);
    await pump(tester, AppRoutes.device(boilerDeviceId));

    expect(find.byKey(const ValueKey('device-boiler')), findsNothing);
  });

  testWidgets('a device that is not a boiler leads back to its details', (
    tester,
  ) async {
    devices.details[boilerDeviceId] = boilerDetail(entities: const []);
    await pump(tester, AppRoutes.deviceBoiler(boilerDeviceId));

    await tester.tap(find.byType(OutlinedButton));
    await tester.pump();
    await tester.pump();

    expect(find.byType(DeviceDetailScreen), findsOneWidget);
  });

  testWidgets('a gone device and a refusal lead home', (tester) async {
    devices.detailFailure = const ApiFailure.notFound(code: 'DEVICE_NOT_FOUND');
    await pump(tester, AppRoutes.deviceBoiler(boilerDeviceId));
    await tester.tap(find.byType(OutlinedButton));
    await tester.pump();
    expect(find.text('HOME-SCREEN'), findsOneWidget);

    devices.detailFailure = const ApiFailure.forbidden(code: 'HOME_FORBIDDEN');
    await pump(tester, AppRoutes.deviceBoiler(boilerDeviceId));
    await tester.tap(find.byType(OutlinedButton));
    await tester.pump();
    expect(find.text('HOME-SCREEN'), findsOneWidget);
  });

  testWidgets('scrolling counts as interaction; a stale configuration', (
    tester,
  ) async {
    boiler.result = boilerConfig(online: false);
    await pump(tester, AppRoutes.deviceBoiler(boilerDeviceId));

    final pointer = TestPointer(1, PointerDeviceKind.mouse);
    pointer.hover(tester.getCenter(find.byType(BoilerScreen)));
    await tester.sendEventToBinding(pointer.scroll(const Offset(0, 20)));
    await tester.pump();

    expect(find.text('nieaktualna'), findsOneWidget);
  });

  testWidgets('no right to read the home leads back to the details', (
    tester,
  ) async {
    devices.details[boilerDeviceId] = boilerDetail(homeId: otherHomeId);
    await pump(
      tester,
      AppRoutes.deviceBoiler(boilerDeviceId),
      homes: activeHome(HomeRole.viewer),
    );

    await tester.tap(find.byType(OutlinedButton));
    await tester.pump();
    await tester.pump();

    expect(find.byType(DeviceDetailScreen), findsOneWidget);
  });
}
