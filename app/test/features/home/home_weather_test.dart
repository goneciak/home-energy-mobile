import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/data/scope_key.dart';
import 'package:gi_home/src/core/lifecycle/app_foreground.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/devices/application/device_repositories.dart';
import 'package:gi_home/src/features/environment/application/environment_providers.dart';
import 'package:gi_home/src/features/environment/presentation/weather_screen.dart';
import 'package:gi_home/src/features/home/presentation/home_screen.dart';
import 'package:gi_home/src/features/homes/application/data_scope.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/environment_fixtures.dart';
import '../../support/fake_device_source.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';

/// Answers the current weather from [reads], one per request.
class _Scripted extends FakeEnvironmentSource {
  new(this.reads);

  final List<
    Future<EnvironmentResult<WeatherEnvelope<CurrentWeather>>> Function()
  >
  reads;

  @override
  Future<EnvironmentResult<WeatherEnvelope<CurrentWeather>>> weatherCurrent() {
    calls.add('weatherCurrent');
    return reads.removeAt(0)();
  }
}

Future<EnvironmentResult<WeatherEnvelope<CurrentWeather>>> _weather() async =>
    EnvironmentAvailable(currentWeather());

Future<EnvironmentResult<WeatherEnvelope<CurrentWeather>>> _down() async =>
    throw const ApiFailure.unreachable();

class _Home extends Notifier<String> {
  @override
  String build() => 'a';

  // A test hook, not a setter of a value somebody reads back.
  // ignore: use_setters_to_change_properties
  void select(String home) => state = home;
}

final _homeProvider = NotifierProvider<_Home, String>(_Home.new);

void main() {
  const temperature = '3,4 °C · Częściowe zachmurzenie';

  Future<void> pumpHome(
    WidgetTester tester,
    Map<String, FakeEnvironmentSource> sources,
  ) async {
    tester.view
      ..physicalSize = const Size(1200, 6000)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      testScreen(
        const HomeScreen(),
        overrides: [
          deviceReadSourceProvider.overrideWithValue(
            FakeDeviceSource(
              deviceList: fixtureDevices(),
              roomList: fixtureRooms(),
            ),
          ),
          dataScopeProvider.overrideWith((ref) {
            final home = ref.watch(_homeProvider);
            return DataScope(
              key: ScopeKey(instance: 'i', user: 'u', home: home),
              homeId: home,
            );
          }),
          environmentSourceProvider.overrideWith(
            (ref) => sources[ref.watch(_homeProvider)]!,
          ),
          currentUserProvider.overrideWithValue(null),
          appForegroundProvider.overrideWithValue(AppForeground()),
          clockProvider.overrideWithValue(() => environmentNow),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  void selectHome(WidgetTester tester, String home) =>
      ProviderScope.containerOf(tester.element(find.byType(HomeScreen)))
          .read(_homeProvider.notifier)
          .select(home);

  Future<void> openWeather(WidgetTester tester) async {
    Navigator.of(tester.element(find.byType(HomeScreen)))
        .push(MaterialPageRoute<void>(builder: (_) => const WeatherScreen()));
    await tester.pumpAndSettle();
  }

  testWidgets("another home never shows the previous home's weather", (
    tester,
  ) async {
    final answer =
        Completer<EnvironmentResult<WeatherEnvelope<CurrentWeather>>>();
    final b = _Scripted([() => answer.future, _down]);
    await pumpHome(tester, {
      'a': _Scripted([_weather]),
      'b': b,
    });
    expect(find.text(temperature), findsOneWidget);

    selectHome(tester, 'b');
    await tester.pump();
    await tester.pump();
    expect(find.text(temperature), findsNothing, reason: 'while loading');

    answer.completeError(const ApiFailure.unreachable());
    await tester.pumpAndSettle();
    expect(find.text(temperature), findsNothing, reason: 'after a failure');
    expect(b.calls, ['weatherCurrent']);

    // Nor on the weather screen, which reads again on opening.
    await openWeather(tester);
    expect(find.text('3,4 °C'), findsNothing);
  });

  testWidgets('opening the weather screen reads the current weather again', (
    tester,
  ) async {
    final answer =
        Completer<EnvironmentResult<WeatherEnvelope<CurrentWeather>>>();
    final a = _Scripted([_weather, () => answer.future]);
    await pumpHome(tester, {'a': a});
    expect(a.calls, ['weatherCurrent']);

    await openWeather(tester);
    expect(a.calls.where((c) => c == 'weatherCurrent'), hasLength(2));
    // The value Home had stays on screen meanwhile.
    expect(find.text('3,4 °C'), findsOneWidget);
    answer.complete(const EnvironmentNoData());
    await tester.pumpAndSettle();
    expect(find.text('3,4 °C'), findsNothing);
  });

  testWidgets('an error Home got does not stick on the weather screen', (
    tester,
  ) async {
    final a = _Scripted([_down, _weather]);
    await pumpHome(tester, {'a': a});

    await openWeather(tester);
    expect(find.text('3,4 °C'), findsOneWidget);
  });
}
