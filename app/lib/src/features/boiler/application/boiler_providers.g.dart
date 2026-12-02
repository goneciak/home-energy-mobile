// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'boiler_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The GI Boiler endpoint of the saved appliance; only read once signed in,
/// i.e. when a client exists.

@ProviderFor(boilerReadSource)
final boilerReadSourceProvider = BoilerReadSourceProvider._();

/// The GI Boiler endpoint of the saved appliance; only read once signed in,
/// i.e. when a client exists.

final class BoilerReadSourceProvider
    extends
        $FunctionalProvider<
          BoilerReadSource,
          BoilerReadSource,
          BoilerReadSource
        >
    with $Provider<BoilerReadSource> {
  /// The GI Boiler endpoint of the saved appliance; only read once signed in,
  /// i.e. when a client exists.
  BoilerReadSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'boilerReadSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$boilerReadSourceHash();

  @$internal
  @override
  $ProviderElement<BoilerReadSource> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BoilerReadSource create(Ref ref) {
    return boilerReadSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BoilerReadSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BoilerReadSource>(value),
    );
  }
}

String _$boilerReadSourceHash() => r'ceaae0b42b8e90e7bc3968e0fa9c60a3d4ff6c3f';

/// `GET /devices/:id/boiler/config`, polled every
/// [FreshnessPolicy.boilerConfig] while the GI Boiler screen is visible and
/// the app is in the foreground. The live values come from the device
/// details poll; this adds the device-confirmed setpoint and the
/// configuration diagnostics.
///
/// A route this GI Core lacks (`HTTP_404`), a missing device (404) or a
/// refusal (403) stop the polling: the screen then shows the entities alone.
/// Only an explicit [refresh] asks again.

@ProviderFor(BoilerConfigNotifier)
final boilerConfigProvider = BoilerConfigNotifierFamily._();

/// `GET /devices/:id/boiler/config`, polled every
/// [FreshnessPolicy.boilerConfig] while the GI Boiler screen is visible and
/// the app is in the foreground. The live values come from the device
/// details poll; this adds the device-confirmed setpoint and the
/// configuration diagnostics.
///
/// A route this GI Core lacks (`HTTP_404`), a missing device (404) or a
/// refusal (403) stop the polling: the screen then shows the entities alone.
/// Only an explicit [refresh] asks again.
final class BoilerConfigNotifierProvider
    extends $NotifierProvider<BoilerConfigNotifier, PolledData<BoilerConfig>> {
  /// `GET /devices/:id/boiler/config`, polled every
  /// [FreshnessPolicy.boilerConfig] while the GI Boiler screen is visible and
  /// the app is in the foreground. The live values come from the device
  /// details poll; this adds the device-confirmed setpoint and the
  /// configuration diagnostics.
  ///
  /// A route this GI Core lacks (`HTTP_404`), a missing device (404) or a
  /// refusal (403) stop the polling: the screen then shows the entities alone.
  /// Only an explicit [refresh] asks again.
  BoilerConfigNotifierProvider._({
    required BoilerConfigNotifierFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'boilerConfigProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$boilerConfigNotifierHash();

  @override
  String toString() {
    return r'boilerConfigProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  BoilerConfigNotifier create() => BoilerConfigNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PolledData<BoilerConfig> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PolledData<BoilerConfig>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is BoilerConfigNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$boilerConfigNotifierHash() =>
    r'0a4509c725eaad73810dec8fc9c5b2a64f22a694';

/// `GET /devices/:id/boiler/config`, polled every
/// [FreshnessPolicy.boilerConfig] while the GI Boiler screen is visible and
/// the app is in the foreground. The live values come from the device
/// details poll; this adds the device-confirmed setpoint and the
/// configuration diagnostics.
///
/// A route this GI Core lacks (`HTTP_404`), a missing device (404) or a
/// refusal (403) stop the polling: the screen then shows the entities alone.
/// Only an explicit [refresh] asks again.

final class BoilerConfigNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
          BoilerConfigNotifier,
          PolledData<BoilerConfig>,
          PolledData<BoilerConfig>,
          PolledData<BoilerConfig>,
          String
        > {
  BoilerConfigNotifierFamily._()
    : super(
        retry: null,
        name: r'boilerConfigProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// `GET /devices/:id/boiler/config`, polled every
  /// [FreshnessPolicy.boilerConfig] while the GI Boiler screen is visible and
  /// the app is in the foreground. The live values come from the device
  /// details poll; this adds the device-confirmed setpoint and the
  /// configuration diagnostics.
  ///
  /// A route this GI Core lacks (`HTTP_404`), a missing device (404) or a
  /// refusal (403) stop the polling: the screen then shows the entities alone.
  /// Only an explicit [refresh] asks again.

  BoilerConfigNotifierProvider call(String deviceId) =>
      BoilerConfigNotifierProvider._(argument: deviceId, from: this);

  @override
  String toString() => r'boilerConfigProvider';
}

/// `GET /devices/:id/boiler/config`, polled every
/// [FreshnessPolicy.boilerConfig] while the GI Boiler screen is visible and
/// the app is in the foreground. The live values come from the device
/// details poll; this adds the device-confirmed setpoint and the
/// configuration diagnostics.
///
/// A route this GI Core lacks (`HTTP_404`), a missing device (404) or a
/// refusal (403) stop the polling: the screen then shows the entities alone.
/// Only an explicit [refresh] asks again.

abstract class _$BoilerConfigNotifier
    extends $Notifier<PolledData<BoilerConfig>> {
  late final _$args = ref.$arg as String;
  String get deviceId => _$args;

  PolledData<BoilerConfig> build(String deviceId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<PolledData<BoilerConfig>, PolledData<BoilerConfig>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PolledData<BoilerConfig>, PolledData<BoilerConfig>>,
              PolledData<BoilerConfig>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
