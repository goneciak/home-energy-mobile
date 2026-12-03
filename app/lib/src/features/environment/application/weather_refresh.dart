import 'dart:async';

import 'package:gi_home/src/features/environment/application/environment_providers.dart';
import 'package:gi_home/src/features/homes/application/permission_providers.dart';
import 'package:gi_home/src/features/homes/domain/permission_resolver.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'weather_refresh.g.dart';

/// How long after a refresh the next one is not offered.
const Duration weatherRefreshCooldown = Duration(seconds: 60);

/// Whether "refresh the weather" is offered (OWNER, ADMIN and SERVICE).
@Riverpod(keepAlive: true)
bool weatherRefreshAllowed(Ref ref) {
  try {
    return ref
        .watch(accessContextProvider)
        .allows(HomeOperation.refreshWeather);
  } on Object {
    // A screen hosted on its own has no session.
    return false;
  }
}

/// Asks GI Core to fetch the weather again. The state is whether the next
/// request is held back: one is in flight or the cooldown runs. Never
/// retried; a success only makes the app read the weather again.
@Riverpod(keepAlive: true)
class WeatherRefresh extends _$WeatherRefresh {
  Timer? _cooldown;

  @override
  bool build() {
    // Another home or GI Core starts afresh.
    ref
      ..watch(environmentSourceProvider)
      ..onDispose(() => _cooldown?.cancel());
    return false;
  }

  /// The failure to explain, or `null`.
  Future<Object?> run() async {
    if (state || !ref.read(weatherRefreshAllowedProvider)) return null;
    final source = ref.read(environmentSourceProvider);
    state = true;
    Object? failure;
    try {
      await source.refreshWeather();
    } on Object catch (error) {
      failure = error;
    }
    // The home or the GI Core was left meanwhile.
    if (!ref.mounted ||
        !identical(source, ref.read(environmentSourceProvider))) {
      return null;
    }
    if (failure == null) {
      ref
        ..invalidate(weatherCurrentProvider)
        ..invalidate(weatherHourlyProvider)
        ..invalidate(weatherDailyProvider);
    }
    _cooldown = Timer(weatherRefreshCooldown, () => state = false);
    return failure;
  }
}
