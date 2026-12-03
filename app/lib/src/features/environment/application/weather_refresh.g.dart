// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weather_refresh.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether "refresh the weather" is offered (OWNER, ADMIN and SERVICE).

@ProviderFor(weatherRefreshAllowed)
final weatherRefreshAllowedProvider = WeatherRefreshAllowedProvider._();

/// Whether "refresh the weather" is offered (OWNER, ADMIN and SERVICE).

final class WeatherRefreshAllowedProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether "refresh the weather" is offered (OWNER, ADMIN and SERVICE).
  WeatherRefreshAllowedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'weatherRefreshAllowedProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$weatherRefreshAllowedHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return weatherRefreshAllowed(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$weatherRefreshAllowedHash() =>
    r'9f3c503e5b3c651925349a8f53c3e0cf8fe27362';

/// Asks GI Core to fetch the weather again. The state is whether the next
/// request is held back: one is in flight or the cooldown runs. Never
/// retried; a success only makes the app read the weather again.

@ProviderFor(WeatherRefresh)
final weatherRefreshProvider = WeatherRefreshProvider._();

/// Asks GI Core to fetch the weather again. The state is whether the next
/// request is held back: one is in flight or the cooldown runs. Never
/// retried; a success only makes the app read the weather again.
final class WeatherRefreshProvider
    extends $NotifierProvider<WeatherRefresh, bool> {
  /// Asks GI Core to fetch the weather again. The state is whether the next
  /// request is held back: one is in flight or the cooldown runs. Never
  /// retried; a success only makes the app read the weather again.
  WeatherRefreshProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'weatherRefreshProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$weatherRefreshHash();

  @$internal
  @override
  WeatherRefresh create() => WeatherRefresh();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$weatherRefreshHash() => r'e288b59d10f2175f5a49895790e0ee6904c57bee';

/// Asks GI Core to fetch the weather again. The state is whether the next
/// request is held back: one is in flight or the cooldown runs. Never
/// retried; a success only makes the app read the weather again.

abstract class _$WeatherRefresh extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
