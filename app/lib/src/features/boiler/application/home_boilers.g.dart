// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_boilers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Which listed devices are a GI Boiler, by device id.
///
/// The device list does not tell; [isGiBoiler] needs the entities. So each
/// GI Edge device is looked at once (`GET /devices/:id`, or the details the
/// app already holds) and the verdict is kept until the home, the appliance
/// or the user changes. Nothing is polled. A look that failed, or found no
/// entities yet, is repeated after [retryAfter] or on [retry].

@ProviderFor(GiBoilerRegistry)
final giBoilerRegistryProvider = GiBoilerRegistryProvider._();

/// Which listed devices are a GI Boiler, by device id.
///
/// The device list does not tell; [isGiBoiler] needs the entities. So each
/// GI Edge device is looked at once (`GET /devices/:id`, or the details the
/// app already holds) and the verdict is kept until the home, the appliance
/// or the user changes. Nothing is polled. A look that failed, or found no
/// entities yet, is repeated after [retryAfter] or on [retry].
final class GiBoilerRegistryProvider
    extends $NotifierProvider<GiBoilerRegistry, Map<String, bool>> {
  /// Which listed devices are a GI Boiler, by device id.
  ///
  /// The device list does not tell; [isGiBoiler] needs the entities. So each
  /// GI Edge device is looked at once (`GET /devices/:id`, or the details the
  /// app already holds) and the verdict is kept until the home, the appliance
  /// or the user changes. Nothing is polled. A look that failed, or found no
  /// entities yet, is repeated after [retryAfter] or on [retry].
  GiBoilerRegistryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'giBoilerRegistryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$giBoilerRegistryHash();

  @$internal
  @override
  GiBoilerRegistry create() => GiBoilerRegistry();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, bool> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, bool>>(value),
    );
  }
}

String _$giBoilerRegistryHash() => r'2616e55f1ec3c93d87ca837bf342a7e427b2e0ec';

/// Which listed devices are a GI Boiler, by device id.
///
/// The device list does not tell; [isGiBoiler] needs the entities. So each
/// GI Edge device is looked at once (`GET /devices/:id`, or the details the
/// app already holds) and the verdict is kept until the home, the appliance
/// or the user changes. Nothing is polled. A look that failed, or found no
/// entities yet, is repeated after [retryAfter] or on [retry].

abstract class _$GiBoilerRegistry extends $Notifier<Map<String, bool>> {
  Map<String, bool> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Map<String, bool>, Map<String, bool>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Map<String, bool>, Map<String, bool>>,
              Map<String, bool>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The GI Boilers among the devices of the current home that the user may
/// read, by name.

@ProviderFor(homeBoilers)
final homeBoilersProvider = HomeBoilersProvider._();

/// The GI Boilers among the devices of the current home that the user may
/// read, by name.

final class HomeBoilersProvider
    extends
        $FunctionalProvider<
          List<DeviceListItem>,
          List<DeviceListItem>,
          List<DeviceListItem>
        >
    with $Provider<List<DeviceListItem>> {
  /// The GI Boilers among the devices of the current home that the user may
  /// read, by name.
  HomeBoilersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeBoilersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeBoilersHash();

  @$internal
  @override
  $ProviderElement<List<DeviceListItem>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<DeviceListItem> create(Ref ref) {
    return homeBoilers(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<DeviceListItem> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<DeviceListItem>>(value),
    );
  }
}

String _$homeBoilersHash() => r'6becfa5f048b42fd440eba31916506aad6b0fd81';
