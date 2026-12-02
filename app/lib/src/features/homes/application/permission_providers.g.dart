// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'permission_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What every permission check asks: the instance role and the homes.

@ProviderFor(accessContext)
final accessContextProvider = AccessContextProvider._();

/// What every permission check asks: the instance role and the homes.

final class AccessContextProvider
    extends $FunctionalProvider<AccessContext, AccessContext, AccessContext>
    with $Provider<AccessContext> {
  /// What every permission check asks: the instance role and the homes.
  AccessContextProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'accessContextProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accessContextHash();

  @$internal
  @override
  $ProviderElement<AccessContext> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AccessContext create(Ref ref) {
    return accessContext(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AccessContext value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AccessContext>(value),
    );
  }
}

String _$accessContextHash() => r'ebeaa3ac8887539ef0566f2faa14e6b5566edfa6';

/// The home of device [deviceId], from what the app last read about it;
/// `null` when unknown or on a GI Core without homes.

@ProviderFor(deviceHomeId)
final deviceHomeIdProvider = DeviceHomeIdFamily._();

/// The home of device [deviceId], from what the app last read about it;
/// `null` when unknown or on a GI Core without homes.

final class DeviceHomeIdProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  /// The home of device [deviceId], from what the app last read about it;
  /// `null` when unknown or on a GI Core without homes.
  DeviceHomeIdProvider._({
    required DeviceHomeIdFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'deviceHomeIdProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$deviceHomeIdHash();

  @override
  String toString() {
    return r'deviceHomeIdProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    final argument = this.argument as String;
    return deviceHomeId(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DeviceHomeIdProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$deviceHomeIdHash() => r'f63be9f5b31041eebf7b69d71eb1b38fe524bc3d';

/// The home of device [deviceId], from what the app last read about it;
/// `null` when unknown or on a GI Core without homes.

final class DeviceHomeIdFamily extends $Family
    with $FunctionalFamilyOverride<String?, String> {
  DeviceHomeIdFamily._()
    : super(
        retry: null,
        name: r'deviceHomeIdProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The home of device [deviceId], from what the app last read about it;
  /// `null` when unknown or on a GI Core without homes.

  DeviceHomeIdProvider call(String deviceId) =>
      DeviceHomeIdProvider._(argument: deviceId, from: this);

  @override
  String toString() => r'deviceHomeIdProvider';
}
