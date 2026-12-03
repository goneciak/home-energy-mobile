// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pairing_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The pairing endpoints of the saved appliance; `null` without a client.

@ProviderFor(pairingSource)
final pairingSourceProvider = PairingSourceProvider._();

/// The pairing endpoints of the saved appliance; `null` without a client.

final class PairingSourceProvider
    extends $FunctionalProvider<PairingSource?, PairingSource?, PairingSource?>
    with $Provider<PairingSource?> {
  /// The pairing endpoints of the saved appliance; `null` without a client.
  PairingSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pairingSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pairingSourceHash();

  @$internal
  @override
  $ProviderElement<PairingSource?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PairingSource? create(Ref ref) {
    return pairingSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PairingSource? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PairingSource?>(value),
    );
  }
}

String _$pairingSourceHash() => r'408571d9edee99a4be2c5b75bfac8bf2a705f06b';

/// Where the open pairing is remembered: the phone, or memory in demo mode.

@ProviderFor(pairingStore)
final pairingStoreProvider = PairingStoreProvider._();

/// Where the open pairing is remembered: the phone, or memory in demo mode.

final class PairingStoreProvider
    extends $FunctionalProvider<PairingStore, PairingStore, PairingStore>
    with $Provider<PairingStore> {
  /// Where the open pairing is remembered: the phone, or memory in demo mode.
  PairingStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pairingStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pairingStoreHash();

  @$internal
  @override
  $ProviderElement<PairingStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PairingStore create(Ref ref) {
    return pairingStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PairingStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PairingStore>(value),
    );
  }
}

String _$pairingStoreHash() => r'0f82f404e108fa3addceb94a07c9767128e663e2';

/// Whether "Add device" is offered: a GI Core with homes and the right to
/// manage the devices of the active one.

@ProviderFor(pairingAllowed)
final pairingAllowedProvider = PairingAllowedProvider._();

/// Whether "Add device" is offered: a GI Core with homes and the right to
/// manage the devices of the active one.

final class PairingAllowedProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether "Add device" is offered: a GI Core with homes and the right to
  /// manage the devices of the active one.
  PairingAllowedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pairingAllowedProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pairingAllowedHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return pairingAllowed(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$pairingAllowedHash() => r'b9ac9ceb192bc6739657ca3e88010a65921c5376';

/// Whether a device of home [homeId] may be unpaired.

@ProviderFor(unpairAllowed)
final unpairAllowedProvider = UnpairAllowedFamily._();

/// Whether a device of home [homeId] may be unpaired.

final class UnpairAllowedProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether a device of home [homeId] may be unpaired.
  UnpairAllowedProvider._({
    required UnpairAllowedFamily super.from,
    required String? super.argument,
  }) : super(
         retry: null,
         name: r'unpairAllowedProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$unpairAllowedHash();

  @override
  String toString() {
    return r'unpairAllowedProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    final argument = this.argument as String?;
    return unpairAllowed(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is UnpairAllowedProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$unpairAllowedHash() => r'21a562d10ce1214816cbcc4500d51dbe9f42634f';

/// Whether a device of home [homeId] may be unpaired.

final class UnpairAllowedFamily extends $Family
    with $FunctionalFamilyOverride<bool, String?> {
  UnpairAllowedFamily._()
    : super(
        retry: null,
        name: r'unpairAllowedProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// Whether a device of home [homeId] may be unpaired.

  UnpairAllowedProvider call(String? homeId) =>
      UnpairAllowedProvider._(argument: homeId, from: this);

  @override
  String toString() => r'unpairAllowedProvider';
}

/// "Add device" for the active home.
///
/// The claim is sent once and never retried. An open pairing is asked about
/// every [pairingPollInterval] while the app is in the foreground and its
/// home is the active one, whichever screen is shown: GI Core finishes it
/// only when asked. It belongs to the appliance, account and home it was
/// claimed for; answers that arrive after one of those changed are only
/// remembered for that scope, never shown in another.

@ProviderFor(PairingController)
final pairingControllerProvider = PairingControllerProvider._();

/// "Add device" for the active home.
///
/// The claim is sent once and never retried. An open pairing is asked about
/// every [pairingPollInterval] while the app is in the foreground and its
/// home is the active one, whichever screen is shown: GI Core finishes it
/// only when asked. It belongs to the appliance, account and home it was
/// claimed for; answers that arrive after one of those changed are only
/// remembered for that scope, never shown in another.
final class PairingControllerProvider
    extends $NotifierProvider<PairingController, PairingFlow> {
  /// "Add device" for the active home.
  ///
  /// The claim is sent once and never retried. An open pairing is asked about
  /// every [pairingPollInterval] while the app is in the foreground and its
  /// home is the active one, whichever screen is shown: GI Core finishes it
  /// only when asked. It belongs to the appliance, account and home it was
  /// claimed for; answers that arrive after one of those changed are only
  /// remembered for that scope, never shown in another.
  PairingControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pairingControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pairingControllerHash();

  @$internal
  @override
  PairingController create() => PairingController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PairingFlow value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PairingFlow>(value),
    );
  }
}

String _$pairingControllerHash() => r'add7df3ee577ba09e0113821c4c8dbf333bcbdb4';

/// "Add device" for the active home.
///
/// The claim is sent once and never retried. An open pairing is asked about
/// every [pairingPollInterval] while the app is in the foreground and its
/// home is the active one, whichever screen is shown: GI Core finishes it
/// only when asked. It belongs to the appliance, account and home it was
/// claimed for; answers that arrive after one of those changed are only
/// remembered for that scope, never shown in another.

abstract class _$PairingController extends $Notifier<PairingFlow> {
  PairingFlow build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PairingFlow, PairingFlow>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PairingFlow, PairingFlow>,
              PairingFlow,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Unpairing a device.

@ProviderFor(deviceUnpairing)
final deviceUnpairingProvider = DeviceUnpairingProvider._();

/// Unpairing a device.

final class DeviceUnpairingProvider
    extends
        $FunctionalProvider<DeviceUnpairing, DeviceUnpairing, DeviceUnpairing>
    with $Provider<DeviceUnpairing> {
  /// Unpairing a device.
  DeviceUnpairingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceUnpairingProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceUnpairingHash();

  @$internal
  @override
  $ProviderElement<DeviceUnpairing> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DeviceUnpairing create(Ref ref) {
    return deviceUnpairing(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeviceUnpairing value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeviceUnpairing>(value),
    );
  }
}

String _$deviceUnpairingHash() => r'c57aa420397befd8533cb73f6d07e177160f1451';
