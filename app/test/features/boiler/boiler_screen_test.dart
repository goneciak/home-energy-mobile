import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/lifecycle/app_foreground.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/core/polling/polling_providers.dart';
import 'package:gi_home/src/core/polling/reachability_tracker.dart';
import 'package:gi_home/src/core/widgets/message_banner.dart';
import 'package:gi_home/src/core/widgets/permission_state.dart';
import 'package:gi_home/src/core/widgets/skeleton.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/boiler/application/boiler_providers.dart';
import 'package:gi_home/src/features/boiler/presentation/boiler_screen.dart';
import 'package:gi_home/src/features/boiler/presentation/widgets/boiler_schematic.dart';
import 'package:gi_home/src/features/devices/application/device_repositories.dart';
import 'package:gi_home/src/features/homes/domain/home_context.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/boiler_fixtures.dart';
import '../../support/fake_device_source.dart';
import '../../support/home_access.dart';
import '../../support/test_app.dart';

const _banner = 'Tryb obserwacji — kotłem steruje dotychczasowy sterownik';

void main() {
  late FakeDeviceSource devices;
  late FakeBoilerSource boiler;
  late DateTime clock;

  setUp(() {
    clock = boilerNow;
    devices = FakeDeviceSource(details: {boilerDeviceId: boilerDetail()});
    boiler = FakeBoilerSource(result: boilerConfig());
  });

  Future<void> pump(
    WidgetTester tester, {
    UserRole role = UserRole.owner,
    HomeContext homes = const HomeContext.unsupported(),
    double textScale = 1,
    Size size = const Size(400, 6000),
    bool settle = true,
    Locale locale = const Locale('pl'),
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
        const BoilerScreen(deviceId: boilerDeviceId),
        locale: locale,
        overrides: [
          deviceReadSourceProvider.overrideWithValue(devices),
          boilerReadSourceProvider.overrideWithValue(boiler),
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

  /// A boiler whose entities were all last seen [seenAgo] ago.
  void seenAgo(
    Duration seenAgo, {
    Map<String, DeviceEntity?> overrides = const {},
  }) {
    devices.details[boilerDeviceId] = boilerDetail(
      entities: shadowBoilerEntities(seenAgo: seenAgo, overrides: overrides),
    );
  }

  void overrideEntities(Map<String, DeviceEntity?> overrides) {
    devices.details[boilerDeviceId] = boilerDetail(
      entities: shadowBoilerEntities(overrides: overrides),
    );
  }

  Finder inGroup(String key, String text) =>
      find.descendant(of: find.byKey(ValueKey(key)), matching: find.text(text));

  group('a healthy SHADOW boiler', () {
    testWidgets('says it only observes, permanently', (tester) async {
      await pump(tester);

      expect(find.widgetWithText(AppBar, 'GI Boiler'), findsOneWidget);
      expect(find.text('Tryb obserwacji'), findsOneWidget);
      expect(find.text(_banner), findsOneWidget);
      expect(find.byKey(const ValueKey('boiler-read-only')), findsOneWidget);
      expect(find.text('Tylko odczyt'), findsOneWidget);
      expect(
        find.textContaining('Nie opisują rzeczywistych wyjść'),
        findsOneWidget,
      );
      // No warning in plain observation.
      expect(find.byKey(const ValueKey('boiler-warning-armed')), findsNothing);
      expect(
        find.byKey(const ValueKey('boiler-warning-modeNotShadow')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('boiler-no-data')), findsNothing);
    });

    testWidgets('the banner cannot be dismissed and nothing is writable', (
      tester,
    ) async {
      await pump(tester);

      for (final type in <Type>[
        Switch,
        Checkbox,
        Radio<int>,
        Slider,
        TextField,
        ElevatedButton,
        FilledButton,
        TextButton,
        IconButton,
        FloatingActionButton,
        Dismissible,
      ]) {
        expect(find.byType(type), findsNothing, reason: '$type');
      }
      final banner = find.byKey(const ValueKey('boiler-observation-banner'));
      await tester.drag(banner, const Offset(-400, 0));
      await tester.pumpAndSettle();
      expect(find.text(_banner), findsOneWidget);
    });

    testWidgets('three tiles: home with setpoint, outdoor, forecast', (
      tester,
    ) async {
      await pump(tester);

      expect(inGroup('boiler-tile-home', 'Dom'), findsOneWidget);
      expect(inGroup('boiler-tile-home', '21,5 °C'), findsOneWidget);
      expect(inGroup('boiler-tile-home', 'zadana 22,0 °C'), findsOneWidget);
      expect(inGroup('boiler-tile-outdoor', '4,5 °C'), findsOneWidget);
      expect(inGroup('boiler-tile-forecast', 'Prognoza'), findsOneWidget);
      expect(inGroup('boiler-tile-forecast', '3,5 °C'), findsOneWidget);
    });

    testWidgets('a simulated or computed tile says so, a measured one not', (
      tester,
    ) async {
      overrideEntities({
        'boiler.temp_room': null,
        'sim.temp_room': boilerEntity('sim.temp_room', 20.0),
        'boiler.temp_outdoor': null,
        'shadow.temp_outdoor': boilerEntity('shadow.temp_outdoor', 5.0),
      });
      await pump(tester);

      expect(
        inGroup('boiler-tile-home', 'symulacja · zadana 22,0 °C'),
        findsOneWidget,
      );
      expect(
        inGroup('boiler-tile-outdoor', 'obliczone, hipotetyczne'),
        findsOneWidget,
      );
      expect(
        inGroup('boiler-tile-forecast', 'obliczone, hipotetyczne'),
        findsOneWidget,
      );
    });

    testWidgets('the measurements carry value, origin and age', (tester) async {
      await pump(tester);

      expect(inGroup('boiler-measurements', 'Pomiary'), findsOneWidget);
      expect(inGroup('boiler-measurements', '62,5 °C'), findsOneWidget);
      expect(inGroup('boiler-measurements', 'Kocioł (zasilanie)'), findsOne);
      expect(
        inGroup('boiler-measurements', 'pomiar · 12 s temu'),
        findsWidgets,
      );
      expect(
        inGroup('boiler-measurements', 'Temperatura czopucha'),
        findsOneWidget,
      );
      // The hopper contents are an estimate, never a measurement.
      expect(inGroup('boiler-measurements', '~ 180 kg szac.'), findsOneWidget);
    });

    testWidgets('what the controller computes is hypothetical', (tester) async {
      await pump(tester);

      expect(
        inGroup('boiler-computed', 'Obliczone przez sterownik (hipotetyczne)'),
        findsOneWidget,
      );
      expect(inGroup('boiler-computed', 'praca'), findsOneWidget);
      expect(inGroup('boiler-computed', '65,0 °C'), findsOneWidget);
      expect(inGroup('boiler-computed', '40%'), findsOneWidget);
      expect(inGroup('boiler-computed', 'tak (hipotet.)'), findsNWidgets(3));
      expect(inGroup('boiler-computed', 'nie (hipotet.)'), findsOneWidget);
      expect(inGroup('boiler-computed', 'bez zmiany (hipotet.)'), findsOne);
      expect(
        inGroup('boiler-computed', 'Podajnik: polecenie obliczone'),
        findsOneWidget,
      );
      expect(
        inGroup('boiler-computed', 'Zasilanie wg pogody (hipotet.)'),
        findsOneWidget,
      );
      // Never the state of a real output.
      expect(find.textContaining('włączony'), findsNothing);
      expect(find.textContaining('Podajnik włączony'), findsNothing);
    });

    testWidgets('no alarms and the diagnostics', (tester) async {
      await pump(tester);

      expect(inGroup('boiler-alarms', 'Brak alarmów'), findsOneWidget);
      expect(inGroup('boiler-diagnostics', 'SHADOW'), findsOneWidget);
      expect(inGroup('boiler-diagnostics', 'w normie'), findsOneWidget);
      expect(inGroup('boiler-diagnostics', '12'), findsOneWidget);
      expect(inGroup('boiler-diagnostics', 'aktualna'), findsOneWidget);
    });

    testWidgets('the diagram is one sentence for a screen reader', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pump(tester);

      expect(
        find.bySemanticsLabel(RegExp('^Schemat instalacji.*Kocioł 62,5 °C')),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp('Polecenia obliczone są hipotetyczne')),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp(r'Kocioł \(zasilanie\), 62,5 °C')),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('a Wi-Fi or other GI Core without the route still shows', (
      tester,
    ) async {
      boiler.result = null;
      await pump(tester);

      expect(
        find.byKey(const ValueKey('boiler-config-unavailable')),
        findsOneWidget,
      );
      expect(inGroup('boiler-tile-home', '21,5 °C'), findsOneWidget);
      // No setpoint without the device's confirmation.
      expect(find.textContaining('zadana 2'), findsNothing);
      expect(inGroup('boiler-diagnostics', '12'), findsNothing);
    });
  });

  group('stale and unavailable values', () {
    testWidgets('a reading older than 2 minutes is not shown, not zero', (
      tester,
    ) async {
      seenAgo(const Duration(minutes: 5));
      await pump(tester);

      expect(find.byKey(const ValueKey('boiler-no-data')), findsOneWidget);
      expect(find.text('62,5 °C'), findsNothing);
      expect(find.text('0,0 °C'), findsNothing);
      expect(inGroup('boiler-tile-home', '--'), findsOneWidget);
      expect(
        inGroup(
          'boiler-measurements',
          'brak aktualnych danych · ostatni odczyt 5 min temu',
        ),
        findsWidgets,
      );
      expect(inGroup('boiler-alarms', 'brak aktualnych danych'), findsOne);
      expect(inGroup('boiler-computed', '--'), findsWidgets);
      expect(find.text('~ 180 kg szac.'), findsNothing);
    });

    testWidgets('a missing sensor is "--" and says there is no data', (
      tester,
    ) async {
      overrideEntities({
        'boiler.temp_outdoor': null,
        'weather.forecast_outdoor': null,
      });
      await pump(tester);

      expect(inGroup('boiler-tile-outdoor', '--'), findsOneWidget);
      expect(inGroup('boiler-tile-forecast', '--'), findsOneWidget);
      expect(
        inGroup('boiler-measurements', 'brak aktualnych danych'),
        findsWidgets,
      );
      expect(inGroup('boiler-tile-home', '21,5 °C'), findsOneWidget);
    });

    testWidgets('a gas thermocouple is called flue gas temperature', (
      tester,
    ) async {
      overrideEntities({
        'diag.flue_surface_c': null,
        'diag.flue_gas_c': boilerEntity('diag.flue_gas_c', 210.0),
      });
      await pump(tester);

      expect(
        inGroup('boiler-measurements', 'Temperatura spalin'),
        findsOneWidget,
      );
      expect(inGroup('boiler-measurements', '210,0 °C'), findsOneWidget);
    });

    testWidgets('simulated and computed temperatures are labelled', (
      tester,
    ) async {
      overrideEntities({
        'boiler.temp_boiler': null,
        'sim.temp_boiler': boilerEntity('sim.temp_boiler', 70.0),
        'boiler.temp_dhw': null,
        'shadow.temp_dhw': boilerEntity('shadow.temp_dhw', 44.0),
      });
      await pump(tester);

      expect(
        inGroup('boiler-measurements', 'symulacja · 12 s temu'),
        findsOneWidget,
      );
      expect(
        inGroup('boiler-measurements', 'obliczone, hipotetyczne · 12 s temu'),
        findsOneWidget,
      );
    });

    testWidgets('minutes and hours are worded as elsewhere', (tester) async {
      seenAgo(const Duration(minutes: 90));
      await pump(tester);

      expect(
        inGroup(
          'boiler-measurements',
          'brak aktualnych danych · ostatni odczyt 1 godz. temu',
        ),
        findsWidgets,
      );
    });
  });

  group('warnings (still read only)', () {
    testWidgets('a mode other than SHADOW', (tester) async {
      overrideEntities({'device.mode': boilerEntity('device.mode', 'ACTIVE')});
      await pump(tester);

      expect(
        find.byKey(const ValueKey('boiler-warning-modeNotShadow')),
        findsOneWidget,
      );
      expect(find.text(_banner), findsOneWidget);
      expect(inGroup('boiler-diagnostics', 'ACTIVE'), findsOneWidget);
      expect(find.byType(Switch), findsNothing);
    });

    testWidgets('no current mode is not confirmation', (tester) async {
      overrideEntities({'device.mode': null});
      await pump(tester);

      expect(
        find.byKey(const ValueKey('boiler-warning-modeUnknown')),
        findsOneWidget,
      );
      expect(inGroup('boiler-diagnostics', '--'), findsWidgets);
    });

    testWidgets('armed outputs: not only observation', (tester) async {
      boiler.result = boilerConfig(diagnostics: {'armed': true});
      await pump(tester);

      expect(
        find.byKey(const ValueKey('boiler-warning-armed')),
        findsOneWidget,
      );
      expect(find.textContaining('to nie jest wyłącznie obserwacja'), findsOne);
      expect(find.byType(Switch), findsNothing);
    });

    testWidgets('an output state the app does not show', (tester) async {
      overrideEntities({
        'device.actuator_state': boilerEntity('device.actuator_state', 'on'),
      });
      await pump(tester);

      expect(
        find.byKey(const ValueKey('boiler-warning-actuatorState')),
        findsOneWidget,
      );
      expect(find.textContaining('włączony'), findsNothing);
    });
  });

  group('armed outputs', () {
    void expectStrongWarning(WidgetTester tester) {
      expect(
        find.byKey(const ValueKey('boiler-warning-armed')),
        findsOneWidget,
      );
      expect(
        tester
            .widget<MessageBanner>(
              find.byKey(const ValueKey('boiler-warning-armed')),
            )
            .tone,
        MessageTone.error,
      );
      expect(find.text('Uzbrojone wyjścia'), findsOneWidget);
      expect(find.text(_banner), findsNothing);
      expect(find.text('Tryb obserwacji'), findsNothing);
      expect(
        find.byKey(const ValueKey('boiler-observation-banner')),
        findsNothing,
      );
      expect(find.textContaining('hipotet'), findsNothing);
      expect(find.textContaining('Hipotet'), findsNothing);
      expect(
        find.textContaining('Nie opisują rzeczywistych wyjść'),
        findsNothing,
      );
      expect(
        find.bySemanticsLabel(
          RegExp('hipotet|nie opisują', caseSensitive: false),
        ),
        findsNothing,
      );
      expect(find.textContaining('nie pokazuje stanu wyjść'), findsOneWidget);
      expect(find.byKey(const ValueKey('boiler-read-only')), findsOneWidget);
      for (final type in <Type>[Switch, Checkbox, Slider, TextField]) {
        expect(find.byType(type), findsNothing);
      }
    }

    testWidgets(
      'replace the observation claims while device.mode says SHADOW',
      (tester) async {
        overrideEntities({'diag.armed': boilerEntity('diag.armed', 1)});
        await pump(tester);

        expectStrongWarning(tester);
        expect(inGroup('boiler-computed', 'tak'), findsWidgets);
      },
    );

    testWidgets('the diagram still says its commands are computed', (
      tester,
    ) async {
      overrideEntities({'diag.armed': boilerEntity('diag.armed', 1)});
      await pump(tester);

      Finder drawn(String text) => find.descendant(
        of: find.byType(BoilerSchematic),
        matching: find.text(text),
      );
      // Feeder, fan and pump: a bare "tak" would read as an output state.
      expect(drawn('tak'), findsNothing);
      expect(drawn('tak (obl.)'), findsWidgets);
      expect(drawn('praca (obl.)'), findsOneWidget);
    });

    testWidgets('a stale armed flag counts too', (tester) async {
      overrideEntities({
        'diag.armed': boilerEntity(
          'diag.armed',
          1,
          seenAgo: const Duration(hours: 2),
        ),
      });
      await pump(tester);

      expectStrongWarning(tester);
    });

    testWidgets('in English', (tester) async {
      boiler.result = boilerConfig(diagnostics: {'armed': 1});
      await pump(tester, locale: const Locale('en'));

      expect(find.text('Outputs armed'), findsOneWidget);
      expect(find.textContaining('reports armed outputs'), findsWidgets);
      expect(find.textContaining('ypothetical'), findsNothing);
      expect(find.textContaining('existing controller'), findsNothing);
    });

    testWidgets('not armed: unchanged', (tester) async {
      overrideEntities({'diag.armed': boilerEntity('diag.armed', 0)});
      await pump(tester);

      expect(find.text(_banner), findsOneWidget);
      expect(find.text('Tryb obserwacji'), findsOneWidget);
      expect(find.textContaining('hipotet'), findsWidgets);
      expect(find.byKey(const ValueKey('boiler-warning-armed')), findsNothing);
    });
  });

  group('alarms', () {
    const outage =
        'Podejrzenie wygaśnięcia ognia: zatrzymanie nadzorowane, '
        'zatrzaśnięte, wymaga potwierdzenia na urządzeniu';

    testWidgets('bit 7 is a latched, supervised stop', (tester) async {
      overrideEntities({
        'shadow.alarm_mask': boilerEntity('shadow.alarm_mask', 128),
      });
      await pump(tester);

      expect(inGroup('boiler-alarms', outage), findsOneWidget);
    });

    testWidgets('diag.alarm_mask stands in for a mask that is not current', (
      tester,
    ) async {
      overrideEntities({
        'shadow.alarm_mask': boilerEntity(
          'shadow.alarm_mask',
          0,
          seenAgo: const Duration(minutes: 7),
        ),
        'diag.alarm_mask': boilerEntity('diag.alarm_mask', 128),
      });
      await pump(tester);

      expect(inGroup('boiler-alarms', outage), findsOneWidget);
    });

    testWidgets('bits become texts, unknown bits are kept', (tester) async {
      overrideEntities({
        'shadow.alarm_mask': boilerEntity(
          'shadow.alarm_mask',
          (1 << 1) | (1 << 6) | (1 << 8) | (1 << 12),
        ),
      });
      await pump(tester);

      expect(inGroup('boiler-alarms', 'Przegrzanie'), findsOneWidget);
      expect(inGroup('boiler-alarms', 'Brak paliwa'), findsOneWidget);
      expect(
        inGroup('boiler-alarms', 'Twarde przegrzanie (95 °C)'),
        findsOneWidget,
      );
      expect(inGroup('boiler-alarms', 'Nieznany alarm (bit 12)'), findsOne);
      expect(inGroup('boiler-alarms', 'Brak alarmów'), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('boiler-alarms')),
          matching: find.byIcon(Icons.warning_amber_rounded),
        ),
        findsNWidgets(4),
      );
    });
  });

  group('permissions and other failures', () {
    testWidgets('a viewer of the home reads everything', (tester) async {
      devices.details[boilerDeviceId] = boilerDetail(homeId: testHomeId);
      await pump(
        tester,
        role: UserRole.user,
        homes: activeHome(HomeRole.viewer),
      );

      expect(find.text(_banner), findsOneWidget);
      expect(inGroup('boiler-measurements', '62,5 °C'), findsOneWidget);
      expect(find.byType(PermissionState), findsNothing);
    });

    testWidgets('no relation to the home: nothing is shown', (tester) async {
      devices.details[boilerDeviceId] = boilerDetail(homeId: otherHomeId);
      await pump(
        tester,
        role: UserRole.user,
        homes: activeHome(HomeRole.viewer),
      );

      expect(find.byType(PermissionState), findsOneWidget);
      expect(find.text(_banner), findsNothing);
      expect(find.text('62,5 °C'), findsNothing);
    });

    testWidgets('a device that is not a GI Boiler', (tester) async {
      devices.details[boilerDeviceId] = boilerDetail(entities: const []);
      await pump(tester);

      expect(find.text('To urządzenie nie jest GI Boiler.'), findsOneWidget);
      expect(find.text(_banner), findsNothing);
    });

    testWidgets('a device that is gone', (tester) async {
      devices.detailFailure = const ApiFailure.notFound(
        code: 'DEVICE_NOT_FOUND',
      );
      await pump(tester);

      expect(find.text('Urządzenie zostało usunięte lub zmienione.'), findsOne);
    });

    testWidgets('a refusal has no retry', (tester) async {
      devices.detailFailure = const ApiFailure.forbidden(
        code: 'HOME_FORBIDDEN',
      );
      await pump(tester);

      expect(find.byType(PermissionState), findsOneWidget);
    });

    testWidgets('an unreachable GI Core can be retried', (tester) async {
      devices.detailFailure = const ApiFailure.unreachable();
      await pump(tester);

      expect(find.text(_banner), findsNothing);
      final calls = devices.calls.length;
      devices.detailFailure = null;
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      await tester.pump();

      expect(devices.calls.length, greaterThan(calls));
      expect(find.text(_banner), findsOneWidget);
    });

    testWidgets('the first load shows a skeleton', (tester) async {
      final gate = Completer<void>();
      devices.detailGate = gate.future;
      await pump(tester, settle: false);
      await tester.pump();

      expect(find.byType(Skeleton), findsOneWidget);
      gate.complete();
      await tester.pump();
      await tester.pump();
      expect(find.text(_banner), findsOneWidget);
    });
  });

  group('polling and refresh', () {
    testWidgets('the configuration is read now and every 30 s', (tester) async {
      await pump(tester);
      expect(boiler.calls, hasLength(1));

      clock = boilerNow.add(const Duration(seconds: 31));
      await tester.pump(const Duration(seconds: 31));
      await tester.pump();

      expect(boiler.calls.length, greaterThanOrEqualTo(2));
      expect(
        devices.calls.where((c) => c == 'device:$boilerDeviceId').length,
        greaterThanOrEqualTo(2),
      );
    });

    testWidgets('a route this Core lacks stops the polling', (tester) async {
      boiler.result = null;
      await pump(tester);
      expect(boiler.calls, hasLength(1));

      await tester.pump(const Duration(seconds: 95));
      await tester.pump();

      expect(boiler.calls, hasLength(1));
    });

    testWidgets('a missing device or a refusal stops it too', (tester) async {
      boiler.failure = const ApiFailure.notFound(code: 'DEVICE_NOT_FOUND');
      await pump(tester);
      await tester.pump(const Duration(seconds: 95));
      expect(boiler.calls, hasLength(1));
      expect(
        find.byKey(const ValueKey('boiler-config-unavailable')),
        findsOneWidget,
      );
    });

    testWidgets('an unreachable GI Core is reported by every poller', (
      tester,
    ) async {
      devices.detailFailure = const ApiFailure.unreachable();
      await pump(tester);
      await tester.pump(const Duration(seconds: 3));

      expect(tester.takeException(), isNull);
      expect(find.text(_banner), findsNothing);
    });

    testWidgets('the error another poller found reaches the screen', (
      tester,
    ) async {
      final tracker = ReachabilityTracker()
        ..reportFailure(error: const ApiFailure.unreachable());
      await pump(
        tester,
        overrides: [applianceReachabilityProvider.overrideWithValue(tracker)],
      );
      await tester.pump(const Duration(seconds: 1));

      expect(boiler.calls, isEmpty);
    });

    testWidgets('a forbidden configuration keeps the readings', (tester) async {
      boiler.failure = const ApiFailure.forbidden(code: 'HOME_FORBIDDEN');
      await pump(tester);
      await tester.pump(const Duration(seconds: 95));

      expect(boiler.calls, hasLength(1));
      expect(inGroup('boiler-measurements', '62,5 °C'), findsOneWidget);
    });

    testWidgets('another failure is retried by the poller', (tester) async {
      boiler.failure = const ApiFailure.unexpectedResponse();
      await pump(tester);
      expect(boiler.calls, hasLength(1));

      boiler
        ..failure = null
        ..result = boilerConfig();
      await tester.pump(const Duration(seconds: 6));
      await tester.pump();

      expect(boiler.calls.length, greaterThanOrEqualTo(2));
    });

    testWidgets('pull-to-refresh asks the device and its configuration', (
      tester,
    ) async {
      await pump(tester);
      final configCalls = boiler.calls.length;
      final detailCalls = devices.calls.length;

      unawaited(
        tester
            .state<RefreshIndicatorState>(find.byType(RefreshIndicator))
            .show(),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(boiler.calls.length, greaterThan(configCalls));
      expect(devices.calls.length, greaterThan(detailCalls));
    });
  });

  group('layout', () {
    for (final (name, size) in [
      ('small phone', const Size(320, 568)),
      ('tablet landscape', const Size(840, 600)),
    ]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('$name at text x$scale has no overflow', (tester) async {
          await pump(tester, size: size, textScale: scale);
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(find.text(_banner), findsOneWidget);
          await tester.scrollUntilVisible(
            find.byKey(const ValueKey('boiler-read-only')),
            400,
            scrollable: find.byType(Scrollable).first,
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
