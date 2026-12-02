import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateProvider;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/lifecycle/app_foreground.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/core/polling/polling_providers.dart';
import 'package:gi_home/src/core/polling/reachability_tracker.dart';
import 'package:gi_home/src/core/widgets/permission_state.dart';
import 'package:gi_home/src/core/widgets/skeleton.dart';
import 'package:gi_home/src/core/widgets/status_chip.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/events/application/events_providers.dart';
import 'package:gi_home/src/features/events/data/device_events_read_source.dart';
import 'package:gi_home/src/features/events/domain/events_data.dart';
import 'package:gi_home/src/features/events/presentation/device_events_screen.dart';
import 'package:gi_home/src/features/events/presentation/event_labels.dart';
import 'package:gi_home/src/features/homes/application/data_scope.dart';
import 'package:gi_home/src/features/homes/application/permission_providers.dart';
import 'package:gi_home/src/features/homes/domain/home_context.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/events_fixtures.dart';
import '../../support/fake_core_adapter.dart';
import '../../support/home_access.dart';
import '../../support/test_app.dart';

/// Answers each request only when the test completes it.
class _GatedSource implements DeviceEventsReadSource {
  final List<({int limit, Completer<DeviceEvents> reply})> calls = [];

  @override
  Future<DeviceEvents> events(String deviceId, {required int limit}) {
    final reply = Completer<DeviceEvents>();
    calls.add((limit: limit, reply: reply));
    return reply.future;
  }
}

DeviceEvents _answer(int count) =>
    DeviceEvents(deviceId: eventsDeviceId, events: eventsList(count));

void main() {
  final pl = lookupAppLocalizations(const Locale('pl'));
  final en = lookupAppLocalizations(const Locale('en'));

  group('domain', () {
    test('a full answer may hide older events, a short one does not', () {
      final full = EventsData(events: eventsList(100), limit: 100);
      final short = EventsData(events: eventsList(99), limit: 100);
      final last = EventsData(events: eventsList(500), limit: 500);

      expect(full.mayBeTruncated, isTrue);
      expect(full.nextLimit, 250);
      expect(short.mayBeTruncated, isFalse);
      expect(short.nextLimit, isNull);
      expect(last.mayBeTruncated, isTrue);
      expect(last.nextLimit, isNull);
      expect(full, EventsData(events: full.events, limit: 100));
      expect(
        full.hashCode,
        EventsData(events: full.events, limit: 100).hashCode,
      );
      expect(full == short, isFalse);
    });

    test('severities parse, anything new is unknown', () {
      expect(EventSeverity.parse('WARNING'), EventSeverity.warning);
      expect(EventSeverity.parse('FATAL'), EventSeverity.fatal);
      expect(EventSeverity.parse('warning'), EventSeverity.unknown);
      expect(EventSeverity.parse('NEW'), EventSeverity.unknown);
      expect(EventSeverity.parse('UNKNOWN'), EventSeverity.unknown);
      expect(EventSeverity.values.where((s) => s.needsAttention), [
        EventSeverity.warning,
        EventSeverity.error,
        EventSeverity.critical,
        EventSeverity.fatal,
      ]);
    });
  });

  group('labels', () {
    test('every severity has words, an icon and a tone', () {
      final looks = [
        for (final s in EventSeverity.values) eventSeverityLook(pl, s),
      ];

      expect({for (final l in looks) l.label}, hasLength(looks.length));
      expect({for (final l in looks) l.icon}, hasLength(looks.length));
      expect(
        eventSeverityLook(en, EventSeverity.error).tone,
        StatusTone.danger,
      );
      expect(eventSeverityLook(en, EventSeverity.warning).label, 'Warning');
    });

    test('modules are worded, a new one is shown as sent', () {
      const modules = [
        'NETWORK',
        'WIFI',
        'OTA',
        'SAFETY',
        'WATCHDOG',
        'SENSORS',
        'RELAY',
        'MODBUS',
        'CONFIG',
        'SYSTEM',
        'HEATING',
        'TRANSPORT',
        'STORAGE',
        'SECURITY',
      ];

      expect({
        for (final m in modules) eventModuleLabel(pl, m),
      }, hasLength(modules.length));
      expect(eventModuleLabel(pl, 'SENSORS'), 'Czujniki');
      expect(eventModuleLabel(en, 'RELAY'), 'Relays');
      expect(eventModuleLabel(pl, 'FUTURE'), 'FUTURE');
    });
  });

  group('read source and providers', () {
    late FakeCoreAdapter core;
    late GiCoreClient client;

    setUp(() async {
      core = FakeCoreAdapter({
        'POST /api/v1/auth/login': (_) => jsonReply(
          {'accessToken': 'access', 'expiresIn': 900, 'user': ownerUser},
          headers: {
            'set-cookie': [testSetCookie],
          },
        ),
        'GET /api/v1/devices/$eventsDeviceId/events': (_) => jsonReply({
          'deviceId': eventsDeviceId,
          'events': [
            {
              'id': 'e1',
              'sourceEventId': '1',
              'deviceTimestampMs': '10',
              'severity': 'INFO',
              'module': 'NETWORK',
              'code': 'X',
              'payloadHex': '',
              'receivedAt': '2026-01-02T08:00:00.000Z',
            },
          ],
        }),
      });
      client = GiCoreClient.create(
        address: ApplianceAddress.parse('http://gi-home.local'),
        vault: InMemoryTokenVault(),
        clientInfo: const ClientInfo(appVersion: '0.1.0', platform: 'test'),
        httpClientAdapter: core,
        retryBackoff: (_) => Duration.zero,
      );
      await client.login(email: 'a@gihome.test', password: 'Secret123');
    });

    tearDown(() => client.close());

    test('GET only: the source reads the newest events', () async {
      final events = await GiCoreDeviceEventsReadSource(client)
          .events(eventsDeviceId, limit: 100);

      expect(events.events.single.code, 'X');
      expect(core.requests.last.method, 'GET');
      expect(core.requests.last.uri.queryParameters['limit'], '100');
    });

    test('the provider builds the source of the client', () {
      final container = ProviderContainer(
        overrides: [giCoreClientProvider.overrideWithValue(client)],
      );
      addTearDown(container.dispose);

      expect(
        container.read(deviceEventsReadSourceProvider),
        isA<GiCoreDeviceEventsReadSource>(),
      );
    });

    test('without a client nothing is sent and the call fails', () async {
      final container = ProviderContainer(
        overrides: [giCoreClientProvider.overrideWithValue(null)],
      );
      addTearDown(container.dispose);

      await expectLater(
        container
            .read(deviceEventsReadSourceProvider)
            .events(eventsDeviceId, limit: 100),
        throwsA(isA<StateError>()),
      );
    });

    test('nothing is asked before the home is known', () async {
      final source = FakeEventsSource();
      final container = ProviderContainer(
        overrides: [
          deviceEventsReadSourceProvider.overrideWithValue(source),
          dataScopeProvider.overrideWithValue(const DataScope(ready: false)),
        ],
      );
      addTearDown(container.dispose);
      container.listen(deviceEventsProvider(eventsDeviceId), (_, _) {});

      final state = container.read(deviceEventsProvider(eventsDeviceId));
      await container
          .read(deviceEventsProvider(eventsDeviceId).notifier)
          .refresh();

      expect(state.isRefreshing, isTrue);
      expect(state.data, isNull);
      expect(source.limits, isEmpty);
    });

    test('"more" during a refresh in flight still asks for more', () async {
      final source = _GatedSource();
      final container = ProviderContainer(
        overrides: [
          deviceEventsReadSourceProvider.overrideWithValue(source),
          dataScopeProvider.overrideWithValue(const DataScope()),
          appForegroundProvider.overrideWithValue(AppForeground()),
        ],
      );
      addTearDown(container.dispose);
      container.listen(deviceEventsProvider(eventsDeviceId), (_, _) {});
      await pumpEventQueue();
      expect(source.calls.map((c) => c.limit), [100]);

      final notifier = container.read(
        deviceEventsProvider(eventsDeviceId).notifier,
      );
      final more = notifier.loadMore();
      await pumpEventQueue();
      source.calls[0].reply.complete(_answer(100));
      await pumpEventQueue();
      expect(source.calls.map((c) => c.limit), [100, 250]);
      source.calls[1].reply.complete(_answer(150));
      await more;

      final data = container.read(deviceEventsProvider(eventsDeviceId)).data;
      expect(data?.value.limit, 250);
      expect(data?.value.events, hasLength(150));
    });

    test('an answer for the previous home is dropped', () async {
      final source = _GatedSource();
      final scope = StateProvider<DataScope>((ref) => const DataScope());
      final container = ProviderContainer(
        overrides: [
          deviceEventsReadSourceProvider.overrideWithValue(source),
          dataScopeProvider.overrideWith((ref) => ref.watch(scope)),
          appForegroundProvider.overrideWithValue(AppForeground()),
        ],
      );
      addTearDown(container.dispose);
      container.listen(deviceEventsProvider(eventsDeviceId), (_, _) {});
      await pumpEventQueue();
      expect(source.calls, hasLength(1));

      // A home switch: not ready while the new home loads, then ready.
      container.read(scope.notifier).state = const DataScope(ready: false);
      await pumpEventQueue();
      container.read(scope.notifier).state = const DataScope(homeId: 'b');
      await pumpEventQueue();
      await Future<void>.delayed(const Duration(milliseconds: 400));
      expect(source.calls, hasLength(2));

      source.calls[0].reply.complete(_answer(3));
      await pumpEventQueue();
      expect(container.read(deviceEventsProvider(eventsDeviceId)).data, isNull);

      source.calls[1].reply.complete(_answer(1));
      await pumpEventQueue();
      final data = container.read(deviceEventsProvider(eventsDeviceId)).data;
      expect(data?.value.events, hasLength(1));
    });

    test('a failed home read is shown, not asked around', () {
      const failure = ApiFailure.unreachable();
      final container = ProviderContainer(
        overrides: [
          deviceEventsReadSourceProvider.overrideWithValue(FakeEventsSource()),
          dataScopeProvider.overrideWithValue(
            const DataScope(ready: false, failure: failure),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.listen(deviceEventsProvider(eventsDeviceId), (_, _) {});

      final state = container.read(deviceEventsProvider(eventsDeviceId));

      expect(state.error, failure);
      expect(state.isRefreshing, isFalse);
    });
  });

  group('screen', () {
    late FakeEventsSource source;
    late DateTime clock;

    setUp(() {
      source = FakeEventsSource();
      clock = eventsNow;
    });

    Future<void> pump(
      WidgetTester tester, {
      UserRole role = UserRole.user,
      HomeContext homes = const HomeContext.unsupported(),
      double textScale = 1,
      Size size = const Size(400, 3000),
      bool settle = true,
      List<Override> overrides = const [],
    }) async {
      tester.view
        ..physicalSize = size * 3
        ..devicePixelRatio = 3;
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        testScreen(
          const DeviceEventsScreen(deviceId: eventsDeviceId),
          overrides: [
            deviceEventsReadSourceProvider.overrideWithValue(source),
            currentUserProvider.overrideWithValue(
              CurrentUser(
                id: 'u1',
                email: 'user@example.com',
                firstName: 'Ola',
                mustChangePassword: false,
                role: role,
              ),
            ),
            homesOverride(homes),
            deviceHomeIdProvider(eventsDeviceId).overrideWithValue(null),
            appForegroundProvider.overrideWithValue(AppForeground()),
            clockProvider.overrideWithValue(() => clock),
            ...overrides,
          ],
        ),
      );
      if (settle) {
        await tester.pump();
        await tester.pump();
      }
    }

    testWidgets('lists the newest events with words, not only colour', (
      tester,
    ) async {
      source.all = [
        deviceEvent(
          3,
          severity: 'ERROR',
          module: 'SENSORS',
          code: 'SENSOR_TIMEOUT',
          minutesAgo: 1,
        ),
        deviceEvent(2, severity: 'WARNING', module: 'FUTURE_MODULE'),
        deviceEvent(1, severity: 'SOMETHING_NEW', code: 'X'),
      ];
      await pump(tester);

      expect(find.widgetWithText(AppBar, 'Zdarzenia'), findsOneWidget);
      expect(
        find.text('Najnowsze zdarzenia: 3, od najnowszego.'),
        findsOneWidget,
      );
      expect(find.text('SENSOR_TIMEOUT'), findsOneWidget);
      expect(find.text('Błąd'), findsOneWidget);
      expect(find.text('Czujniki'), findsOneWidget);
      expect(find.text('Ostrzeżenie'), findsOneWidget);
      expect(find.text('FUTURE_MODULE'), findsOneWidget);
      expect(find.text('Nieznany poziom'), findsOneWidget);
      expect(find.textContaining('Wpis 3'), findsOneWidget);
      expect(find.textContaining('Odebrano'), findsNWidgets(3));
      // Nothing is truncated: no more button, no note.
      expect(find.byKey(const ValueKey('events-more')), findsNothing);
      expect(find.byKey(const ValueKey('events-truncated')), findsNothing);
      expect(source.limits, [100]);
    });

    testWidgets('each entry is one sentence for a screen reader', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      source.all = [
        deviceEvent(
          3,
          severity: 'ERROR',
          module: 'SENSORS',
          code: 'SENSOR_TIMEOUT',
        ),
      ];
      await pump(tester);

      expect(
        find.bySemanticsLabel(
          RegExp('^Błąd, Czujniki, SENSOR_TIMEOUT, odebrano '),
        ),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('an empty journal says so', (tester) async {
      source.all = [];
      await pump(tester);

      expect(find.byKey(const ValueKey('events-empty')), findsOneWidget);
      expect(find.text('Brak zapisanych zdarzeń'), findsOneWidget);
      expect(find.byKey(const ValueKey('events-count')), findsNothing);
    });

    testWidgets('a full page offers more, up to the most GI Core allows', (
      tester,
    ) async {
      source.all = eventsList(600);
      await pump(tester);

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('events-truncated')),
        600,
        scrollable: find.byType(Scrollable).first,
        maxScrolls: 200,
      );
      expect(
        find.text('Mogą istnieć starsze zdarzenia niż pokazane.'),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('events-more')),
        600,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const ValueKey('events-more')));
      await tester.pump();
      await tester.pump();
      expect(source.limits, [100, 250]);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('events-more')),
        600,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const ValueKey('events-more')));
      await tester.pump();
      await tester.pump();
      expect(source.limits, [100, 250, 500]);

      // At the limit GI Core allows, it says so and offers nothing more.
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('events-truncated')),
        600,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.text('GI Core nie zwraca starszych zdarzeń niż te 500.'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('events-more')), findsNothing);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(DeviceEventsScreen)),
      );
      await container
          .read(deviceEventsProvider(eventsDeviceId).notifier)
          .loadMore();
      expect(source.limits, [100, 250, 500]);
    });

    testWidgets('a GI Core without the route says so', (tester) async {
      source.failure = const ApiFailure.routeAbsent();
      await pump(tester);

      expect(
        find.text('Ta wersja GI Core nie udostępnia zdarzeń urządzeń.'),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 130));
      expect(source.limits, hasLength(1));
    });

    testWidgets('a missing device', (tester) async {
      source.failure = const ApiFailure.notFound(code: 'DEVICE_NOT_FOUND');
      await pump(tester);

      expect(
        find.text('Urządzenie zostało usunięte lub zmienione.'),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 130));
      expect(source.limits, hasLength(1));
    });

    testWidgets('a refusal has no retry', (tester) async {
      source.failure = const ApiFailure.forbidden(code: 'HOME_FORBIDDEN');
      await pump(tester);

      expect(find.byType(PermissionState), findsOneWidget);
      await tester.pump(const Duration(seconds: 130));
      expect(source.limits, hasLength(1));
    });

    testWidgets('no access to the home shows the permission state', (
      tester,
    ) async {
      await pump(tester, homes: const HomeContext.noHome());

      expect(find.byType(PermissionState), findsOneWidget);
      expect(find.byKey(const ValueKey('events-count')), findsNothing);
    });

    testWidgets('an unreachable GI Core can be retried', (tester) async {
      source.failure = const ApiFailure.unreachable();
      await pump(tester);

      expect(find.byType(FilledButton), findsOneWidget);
      source.failure = null;
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      await tester.pump();

      expect(find.byKey(const ValueKey('events-count')), findsOneWidget);
    });

    testWidgets('a failed refresh keeps the events and says they are old', (
      tester,
    ) async {
      await pump(tester);
      expect(find.byKey(const ValueKey('events-count')), findsOneWidget);

      source.failure = const ApiFailure.unreachable();
      clock = eventsNow.add(const Duration(minutes: 5));
      await tester.pump(const Duration(seconds: 61));
      await tester.pump();

      expect(find.byKey(const ValueKey('events-count')), findsOneWidget);
      expect(find.textContaining('Brak połączenia'), findsOneWidget);
    });

    testWidgets('the first load shows a skeleton', (tester) async {
      await pump(tester, settle: false);

      expect(find.byType(Skeleton), findsOneWidget);
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const ValueKey('events-count')), findsOneWidget);
    });

    testWidgets('the journal is read again every minute', (tester) async {
      await pump(tester);
      expect(source.limits, hasLength(1));

      await tester.pump(const Duration(seconds: 61));
      await tester.pump();

      expect(source.limits.length, greaterThanOrEqualTo(2));
    });

    testWidgets('pull-to-refresh asks again', (tester) async {
      await pump(tester);
      final calls = source.limits.length;

      unawaited(
        tester
            .state<RefreshIndicatorState>(find.byType(RefreshIndicator))
            .show(),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(source.limits.length, greaterThan(calls));
    });

    testWidgets('the error another poller found is shown', (tester) async {
      final tracker = ReachabilityTracker()
        ..reportFailure(error: const ApiFailure.unreachable());
      await pump(
        tester,
        overrides: [applianceReachabilityProvider.overrideWithValue(tracker)],
      );
      await tester.pump(const Duration(seconds: 1));

      expect(source.limits, isEmpty);
      expect(find.byType(FilledButton), findsOneWidget);
    });

    for (final (name, size) in [
      ('small phone', const Size(320, 568)),
      ('tablet landscape', const Size(840, 600)),
    ]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('$name at text x$scale has no overflow', (tester) async {
          source.all = eventsList(100);
          await pump(tester, size: size, textScale: scale);
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          await tester.scrollUntilVisible(
            find.byKey(const ValueKey('events-more')),
            600,
            scrollable: find.byType(Scrollable).first,
            maxScrolls: 400,
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
