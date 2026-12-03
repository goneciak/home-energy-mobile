import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/theme/gi_tokens.dart';
import 'package:gi_home/src/features/devices/presentation/device_labels.dart';
import 'package:gi_home/src/features/environment/domain/environment_rules.dart';
import 'package:gi_home/src/features/environment/presentation/environment_labels.dart';
import 'package:gi_home/src/features/environment/presentation/widgets/attribution_footer.dart';
import 'package:gi_home/src/features/environment/presentation/widgets/environment_card.dart';
import 'package:material_ui/material_ui.dart';

/// The PV production forecast (plan §4.2): hidden when the appliance has
/// no PV or no location (`400`), "no forecast" when it could not get one
/// (`500`). Times are house-local wall times, shown as they come.
class PvForecastCard extends StatelessWidget {
  const new({
    required this.forecast,
    required this.wallNow,
    required this.onRetry,
    super.key,
  });

  final AsyncValue<EnvironmentResult<PvForecast>> forecast;

  /// The house wall clock now (see `houseWallTime`).
  final DateTime wallNow;
  final VoidCallback onRetry;

  /// Whether the card is shown at all: not when PV is not configured.
  static bool isVisible(AsyncValue<EnvironmentResult<PvForecast>> forecast) =>
      forecast.value is! EnvironmentNotConfigured<PvForecast>;

  @override
  Widget build(BuildContext context) {
    if (!isVisible(forecast)) return const SizedBox.shrink();
    final l10n = context.l10n;
    final Widget body;
    if (forecast.hasError && !forecast.hasValue) {
      body = EnvironmentFailure(error: forecast.error!, onRetry: onRetry);
    } else if (!forecast.hasValue) {
      body = const EnvironmentLoading();
    } else {
      body = switch (forecast.requireValue) {
        EnvironmentAvailable(:final value) => _ForecastDetails(
          forecast: value,
          wallNow: wallNow,
        ),
        _ => EnvironmentNotice(
          key: const ValueKey('pv-forecast-no-data'),
          icon: Icons.wifi_off,
          title: l10n.pvForecastNoDataTitle,
          body: l10n.pvForecastNoDataBody,
        ),
      };
    }
    return EnvironmentCard(
      key: const ValueKey('pv-forecast-card'),
      title: l10n.pvForecastSection,
      icon: Icons.solar_power_outlined,
      child: body,
    );
  }
}

class _ForecastDetails extends StatelessWidget {
  const new({required this.forecast, required this.wallNow});

  final PvForecast forecast;
  final DateTime wallNow;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final muted = textTheme.bodyMedium?.copyWith(color: tokens.textMuted);
    final outlook = PvOutlook.of(forecast, wallNow);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (outlook.todayKwh != null || outlook.tomorrowKwh != null)
          Wrap(
            spacing: tokens.gap,
            runSpacing: 4,
            children: [
              if (outlook.todayKwh case final kwh?)
                Text(
                  l10n.pvToday(formatNumber(l10n, kwh)),
                  style: textTheme.titleLarge,
                ),
              if (outlook.tomorrowKwh case final kwh?)
                Text(
                  l10n.pvTomorrow(formatNumber(l10n, kwh)),
                  style: textTheme.titleLarge,
                ),
            ],
          ),
        if (outlook.peak case final peak?) ...[
          const SizedBox(height: 8),
          _HourBars(
            hours: outlook.next,
            peak: peak,
            peakPowerKw: forecast.peakPowerKw,
          ),
          const SizedBox(height: 8),
        ],
        Text(
          l10n.pvForecastPeakPower(formatNumber(l10n, forecast.peakPowerKw)),
          style: muted,
        ),
        const SizedBox(height: 8),
        if (forecast.daily.isEmpty)
          Text(l10n.commonNoData, style: textTheme.bodyMedium),
        for (final day in forecast.daily)
          MergeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          formatWallDay(l10n, day.date),
                          style: textTheme.bodyLarge,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.pvForecastDayEnergy(
                          formatNumber(l10n, day.estimatedProductionKwh),
                        ),
                        style: GiFonts.monospace(textTheme.bodyLarge),
                      ),
                    ],
                  ),
                  if (_peakOf(day.date) case final peak?)
                    Text(
                      l10n.pvForecastDayPeak(
                        formatNumber(l10n, peak.estimatedProductionKw!),
                        formatWallClock(l10n, peak.time),
                      ),
                      style: muted,
                    ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 4),
        Text(
          l10n.pvHouseTimeNote,
          style: textTheme.bodySmall?.copyWith(color: tokens.textMuted),
        ),
        AttributionFooter(
          text: l10n.pvAttributionOpenMeteo,
          linkLabel: l10n.pvAttributionOpenMeteoLink,
          url: Uri.https('open-meteo.com', '/'),
        ),
      ],
    );
  }

  /// The hour of [date] with the highest estimate above zero, if any.
  PvForecastHour? _peakOf(LocalWallTime date) {
    PvForecastHour? peak;
    for (final hour in forecast.hourly) {
      final kw = hour.estimatedProductionKw;
      if (hour.time.date != date || kw == null || kw <= 0) continue;
      if (peak == null || kw > peak.estimatedProductionKw!) peak = hour;
    }
    return peak;
  }
}

/// One bar per hour ahead, as high as the estimate; read out as one
/// sentence naming the best hour.
class _HourBars extends StatelessWidget {
  const new({
    required this.hours,
    required this.peak,
    required this.peakPowerKw,
  });

  final List<PvForecastHour> hours;
  final PvForecastHour peak;
  final double peakPowerKw;

  static const double _height = 48;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    final muted = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: tokens.textMuted);
    final scale = math.max(peakPowerKw, peak.estimatedProductionKw!);
    double heightOf(PvForecastHour hour) {
      final kw = hour.estimatedProductionKw ?? 0;
      if (scale <= 0 || kw <= 0) return 1;
      return math.max(2, _height * kw / scale);
    }

    return Semantics(
      key: const ValueKey('pv-next-hours'),
      container: true,
      excludeSemantics: true,
      label: l10n.pvNextHoursSemantics(
        formatNumber(l10n, peak.estimatedProductionKw!),
        formatWallClock(l10n, peak.time),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.pvNextHoursTitle, style: muted),
          const SizedBox(height: 4),
          SizedBox(
            height: _height,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final hour in hours)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 1),
                      child: ColoredBox(
                        color: tokens.ember,
                        child: SizedBox(height: heightOf(hour)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  formatWallClock(l10n, hours.first.time),
                  style: muted,
                ),
              ),
              Flexible(
                child: Text(
                  formatWallClock(l10n, hours.last.time),
                  style: muted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
