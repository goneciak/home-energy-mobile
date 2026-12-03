import 'package:gi_core_api/gi_core_api.dart';

/// Weather older than this is warned about, even when GI Core does not call
/// it stale (it refreshes a cache older than an hour when asked).
const Duration weatherOldAfter = Duration(hours: 2);

/// Whether weather fetched at [fetchedAt] is old at [now].
bool isWeatherOld(DateTime fetchedAt, DateTime now) =>
    now.toUtc().difference(fetchedAt.toUtc()) > weatherOldAfter;

/// The weather Home may show as "now": available, not stale, not old and
/// with a temperature; otherwise `null`.
CurrentWeather? homeWeather(
  EnvironmentResult<WeatherEnvelope<CurrentWeather>>? result,
  DateTime now,
) {
  final envelope = result?.valueOrNull;
  if (envelope == null ||
      envelope.stale ||
      isWeatherOld(envelope.fetchedAt, now) ||
      envelope.data.temperatureC == null) {
    return null;
  }
  return envelope.data;
}

/// What the PV forecast says about the near future, by the house wall time.
final class PvOutlook {
  const new _({required this.next, this.todayKwh, this.tomorrowKwh, this.peak});

  /// [forecast] seen at [wallNow], a [DateTime] whose fields are the house
  /// wall clock. Days are matched by date and hours by time, never by their
  /// position in the lists.
  factory of(PvForecast forecast, DateTime wallNow) {
    LocalWallTime dayAfter(int days) {
      final day = DateTime.utc(wallNow.year, wallNow.month, wallNow.day + days);
      return LocalWallTime(day.year, day.month, day.day);
    }

    double? energyOf(LocalWallTime date) {
      for (final day in forecast.daily) {
        if (day.date == date) return day.estimatedProductionKwh;
      }
      return null;
    }

    final from = LocalWallTime(
      wallNow.year,
      wallNow.month,
      wallNow.day,
      wallNow.hour,
    );
    final upcoming =
        forecast.hourly.where((hour) => !hour.time.isBefore(from)).toList()
          ..sort((a, b) => a.time.compareTo(b.time));
    final ahead = upcoming.take(hours).toList();
    PvForecastHour? peak;
    for (final hour in ahead) {
      final kw = hour.estimatedProductionKw;
      if (kw == null) continue;
      if (peak == null || kw > peak.estimatedProductionKw!) peak = hour;
    }
    return PvOutlook._(
      todayKwh: energyOf(dayAfter(0)),
      tomorrowKwh: energyOf(dayAfter(1)),
      next: peak == null ? const [] : ahead,
      peak: peak,
    );
  }

  /// How many hours [next] covers.
  static const int hours = 24;

  final double? todayKwh;
  final double? tomorrowKwh;

  /// The hours from the one in progress on; empty without any estimate.
  final List<PvForecastHour> next;

  /// The hour of [next] with the highest estimate.
  final PvForecastHour? peak;
}
