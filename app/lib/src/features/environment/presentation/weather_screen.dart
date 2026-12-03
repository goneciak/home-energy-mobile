import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/errors/failure_messages.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/core/theme/gi_tokens.dart';
import 'package:gi_home/src/core/widgets/localized_snack_bar.dart';
import 'package:gi_home/src/features/environment/application/environment_providers.dart';
import 'package:gi_home/src/features/environment/application/weather_refresh.dart';
import 'package:gi_home/src/features/environment/presentation/environment_labels.dart';
import 'package:gi_home/src/features/environment/presentation/widgets/pv_forecast_card.dart';
import 'package:gi_home/src/features/environment/presentation/widgets/solar_card.dart';
import 'package:gi_home/src/features/environment/presentation/widgets/weather_card.dart';
import 'package:gi_home/src/features/homes/application/data_scope.dart';
import 'package:gi_home/src/features/homes/application/home_context_notifier.dart';
import 'package:material_ui/material_ui.dart';

/// "Pogoda i słońce" (plan §4.2): weather now, by hour and by day, the sun
/// and the PV production forecast. Read-only for every role; each card has
/// its own honest state (G3): no data in the appliance, no location, or GI
/// Home unreachable.
class WeatherScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends ConsumerState<WeatherScreen> {
  @override
  void initState() {
    super.initState();
    // Home keeps the current weather alive below this screen: opening reads
    // it again, showing what Home had meanwhile.
    final current = weatherCurrentProvider(ref.read(dataScopeProvider).key);
    if (!ref.read(current.exists) || ref.read(current).isLoading) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.invalidate(current);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    final now = ref.watch(clockProvider)();
    final zone = ref.watch(houseZoneProvider);
    final scope = ref.watch(dataScopeProvider.select((scope) => scope.key));
    final current = ref.watch(weatherCurrentProvider(scope));
    final hourly = ref.watch(weatherHourlyProvider);
    final daily = ref.watch(weatherDailyProvider);
    final solar = ref.watch(solarStatusProvider);
    final pv = ref.watch(pvForecastProvider);

    void retryWeather() => ref
      ..invalidate(weatherCurrentProvider)
      ..invalidate(weatherHourlyProvider)
      ..invalidate(weatherDailyProvider);

    // A refusal about the home is only solved by reading the homes again.
    void retryHomes(AsyncValue<Object?> failed) {
      if (failed.error case final ApiFailure failure
          when failure.isHomeRequired || failure.isHomeAccessFailure) {
        unawaited(ref.read(homeContextProvider.notifier).refresh());
      }
    }

    Future<void> refresh() async {
      unawaited(ref.read(homeContextProvider.notifier).refresh());
      retryWeather();
      ref
        ..invalidate(solarStatusProvider)
        ..invalidate(pvForecastProvider);
      try {
        await Future.wait([
          ref.read(weatherCurrentProvider(scope).future),
          ref.read(weatherHourlyProvider.future),
          ref.read(weatherDailyProvider.future),
          ref.read(solarStatusProvider.future),
          ref.read(pvForecastProvider.future),
        ]);
      } on Object {
        // Shown by the card that failed.
      }
    }

    final gap = SizedBox(height: tokens.gap);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.weatherTitle),
        actions: const [_RefreshButton()],
      ),
      body: RefreshIndicator(
        onRefresh: refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(tokens.gap),
          children: [
            WeatherCard(
              current: current,
              hourly: hourly,
              daily: daily,
              zone: zone,
              now: now,
              locationMissing: solar.value is EnvironmentNotConfigured,
              onRetry: () {
                retryHomes(current);
                retryWeather();
              },
            ),
            gap,
            SolarCard(
              solar: solar,
              zone: zone,
              onRetry: () {
                retryHomes(solar);
                ref.invalidate(solarStatusProvider);
              },
            ),
            if (PvForecastCard.isVisible(pv)) ...[
              gap,
              PvForecastCard(
                forecast: pv,
                wallNow: houseWallTime(now, zone),
                onRetry: () {
                  retryHomes(pv);
                  ref.invalidate(pvForecastProvider);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Asks GI Core to fetch the weather again; only for the roles that may.
class _RefreshButton extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(weatherRefreshAllowedProvider)) {
      return const SizedBox.shrink();
    }
    final held = ref.watch(weatherRefreshProvider);

    Future<void> run() async {
      final messenger = ScaffoldMessenger.of(context);
      final failure = await ref.read(weatherRefreshProvider.notifier).run();
      if (failure == null || !messenger.mounted) return;
      messenger.showSnackBar(
        localizedSnackBar(
          (l10n) => switch (failure) {
            DomainFailure(statusCode: 400, code: 'HTTP_400') =>
              l10n.weatherRefreshNoLocation,
            _ => l10n.weatherRefreshFailed(failureMessage(l10n, failure)),
          },
        ),
      );
    }

    return IconButton(
      key: const ValueKey('weather-refresh'),
      tooltip: context.l10n.weatherRefresh,
      onPressed: held ? null : () => unawaited(run()),
      icon: const Icon(Icons.refresh),
    );
  }
}
