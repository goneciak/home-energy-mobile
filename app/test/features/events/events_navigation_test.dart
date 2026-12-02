import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/app/router/route_guard.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/lifecycle/app_foreground.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/core/theme/app_theme.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/devices/application/device_repositories.dart';
import 'package:gi_home/src/features/devices/presentation/device_detail_screen.dart';
import 'package:gi_home/src/features/events/application/events_providers.dart';
import 'package:gi_home/src/features/events/presentation/device_events_screen.dart';
import 'package:gi_home/src/features/homes/application/permission_providers.dart';
import 'package:gi_home/src/features/homes/domain/home_context.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/boiler_fixtures.dart';
import '../../support/events_fixtures.dart';
import '../../support/fake_device_source.dart';
import '../../support/home_access.dart';

/// The routes to and from the device events screen.
void main() {
  late FakeDeviceSource devices;
  late FakeEventsSource events;
  late GoRouter router;

  setUp(() {
    devices = FakeDeviceSource(
      details: {eventsDeviceId: boilerDetail(entities: const [])},
    );
    events = FakeEventsSource();
  });

  Future<void> pump(
    WidgetTester tester,
    String initial, {
    HomeContext homes = const HomeContext.unsupported(),
    String? deviceHome,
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
                  path: 'events',
                  builder: (_, state) =>
                      DeviceEventsScreen(deviceId: state.pathParameters['id']!),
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
          deviceEventsReadSourceProvider.overrideWithValue(events),
          currentUserProvider.overrideWithValue(
            const CurrentUser(
              id: 'u1',
              email: 'o@example.com',
              firstName: 'Ola',
              mustChangePassword: false,
              role: UserRole.user,
            ),
          ),
          homesOverride(homes),
          deviceHomeIdProvider(eventsDeviceId).overrideWithValue(deviceHome),
          appForegroundProvider.overrideWithValue(AppForeground()),
          clockProvider.overrideWithValue(() => eventsNow),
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
    expect(AppRoutes.deviceEvents('abc'), '/home/devices/abc/events');
  });

  testWidgets('device details offer the events and open them', (tester) async {
    await pump(tester, AppRoutes.device(eventsDeviceId));

    final entry = find.byKey(const ValueKey('device-events'));
    expect(entry, findsOneWidget);
    await tester.tap(entry);
    await tester.pump();
    await tester.pump();

    expect(find.byType(DeviceEventsScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('events-count')), findsOneWidget);
  });

  testWidgets('a home the user has no role in does not offer them', (
    tester,
  ) async {
    devices.details[eventsDeviceId] = boilerDetail(
      entities: const [],
      homeId: otherHomeId,
    );
    await pump(
      tester,
      AppRoutes.device(eventsDeviceId),
      homes: activeHome(HomeRole.viewer),
      deviceHome: otherHomeId,
    );

    expect(find.byKey(const ValueKey('device-events')), findsNothing);
  });

  testWidgets('a viewer of the home may read the events', (tester) async {
    devices.details[eventsDeviceId] = boilerDetail(
      entities: const [],
      homeId: testHomeId,
    );
    await pump(
      tester,
      AppRoutes.device(eventsDeviceId),
      homes: activeHome(HomeRole.viewer),
      deviceHome: testHomeId,
    );

    expect(find.byKey(const ValueKey('device-events')), findsOneWidget);
  });

  testWidgets('a GI Core without the route leads back to the details', (
    tester,
  ) async {
    events.failure = const ApiFailure.routeAbsent();
    await pump(tester, AppRoutes.deviceEvents(eventsDeviceId));

    await tester.tap(find.byType(OutlinedButton));
    await tester.pump();
    await tester.pump();

    expect(find.byType(DeviceDetailScreen), findsOneWidget);
  });

  testWidgets('a gone device and a refusal lead home', (tester) async {
    events.failure = const ApiFailure.notFound(code: 'DEVICE_NOT_FOUND');
    await pump(tester, AppRoutes.deviceEvents(eventsDeviceId));
    await tester.tap(find.byType(OutlinedButton));
    await tester.pump();
    expect(find.text('HOME-SCREEN'), findsOneWidget);

    events.failure = const ApiFailure.forbidden(code: 'HOME_FORBIDDEN');
    await pump(tester, AppRoutes.deviceEvents(eventsDeviceId));
    await tester.tap(find.byType(OutlinedButton));
    await tester.pump();
    expect(find.text('HOME-SCREEN'), findsOneWidget);
  });

  testWidgets('no right to read the home leads back to the details', (
    tester,
  ) async {
    await pump(
      tester,
      AppRoutes.deviceEvents(eventsDeviceId),
      homes: const HomeContext.noHome(),
    );

    await tester.tap(find.byType(OutlinedButton));
    await tester.pump();
    await tester.pump();

    expect(find.byType(DeviceDetailScreen), findsOneWidget);
  });
}
