import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/environment/domain/environment_rules.dart';
import 'package:gi_home/src/features/environment/domain/weather_icons.dart';

import '../../support/environment_fixtures.dart';

void main() {
  test('weather is old only after more than two hours', () {
    bool old(Duration age) =>
        isWeatherOld(environmentNow.subtract(age), environmentNow);
    expect(old(const Duration(hours: 2)), isFalse);
    expect(old(const Duration(hours: 2, seconds: 1)), isTrue);
    expect(old(const Duration(minutes: -5)), isFalse);
  });

  test('a daily row shows the day glyph of a night symbol', () {
    expect(dailySymbolCode('clearsky_night'), 'clearsky_day');
    expect(dailySymbolCode('partlycloudy_day'), 'partlycloudy_day');
    expect(dailySymbolCode('fair_polartwilight'), 'fair_polartwilight');
    expect(dailySymbolCode('rain'), 'rain');
    expect(dailySymbolCode(null), isNull);
  });

  group('PvOutlook', () {
    PvForecast forecast() => PvForecast(
      peakPowerKw: 5,
      hourly: [
        for (var day = 22; day <= 24; day++)
          for (var hour = 0; hour < 24; hour++)
            PvForecastHour(
              time: LocalWallTime(2026, 11, day, hour),
              estimatedProductionKw: hour == 12 ? day / 10 : 0,
            ),
      ],
      daily: const [
        PvForecastDay(
          date: LocalWallTime(2026, 11, 22),
          estimatedProductionKwh: 1,
        ),
        PvForecastDay(
          date: LocalWallTime(2026, 11, 23),
          estimatedProductionKwh: 2,
        ),
        PvForecastDay(
          date: LocalWallTime(2026, 11, 24),
          estimatedProductionKwh: 3,
        ),
      ],
    );

    test('today and tomorrow are taken by house date, not by index', () {
      final outlook = PvOutlook.of(
        forecast(),
        DateTime.utc(2026, 11, 23, 0, 5),
      );
      expect(outlook.todayKwh, 2);
      expect(outlook.tomorrowKwh, 3);
      final last = PvOutlook.of(forecast(), DateTime.utc(2026, 11, 24, 9));
      expect(last.todayKwh, 3);
      expect(last.tomorrowKwh, isNull);
    });

    test('the next 24 hours start with the house hour in progress', () {
      final outlook = PvOutlook.of(
        forecast(),
        DateTime.utc(2026, 11, 22, 13, 59),
      );
      expect(outlook.next, hasLength(24));
      expect(outlook.next.first.time, const LocalWallTime(2026, 11, 22, 13));
      expect(outlook.next.last.time, const LocalWallTime(2026, 11, 23, 12));
      expect(outlook.peak!.time, const LocalWallTime(2026, 11, 23, 12));
    });

    test('without any estimate there are no bars', () {
      final outlook = PvOutlook.of(
        const PvForecast(
          peakPowerKw: 5,
          hourly: [PvForecastHour(time: LocalWallTime(2026, 11, 22, 12))],
        ),
        environmentNow,
      );
      expect(outlook.next, isEmpty);
      expect(outlook.todayKwh, isNull);
    });
  });

  test('Home shows only fresh weather with a temperature', () {
    final fresh = EnvironmentAvailable(currentWeather());
    expect(homeWeather(fresh, environmentNow)?.temperatureC, 3.4);
    final later = environmentNow.add(const Duration(hours: 2));
    expect(homeWeather(fresh, later), isNull);
    expect(
      homeWeather(
        EnvironmentAvailable(currentWeather(stale: true)),
        environmentNow,
      ),
      isNull,
    );
    expect(homeWeather(const EnvironmentNoData(), environmentNow), isNull);
    expect(homeWeather(null, environmentNow), isNull);
  });
}
