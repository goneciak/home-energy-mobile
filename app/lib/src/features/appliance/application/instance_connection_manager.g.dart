// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'instance_connection_manager.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(instanceConnectionManager)
final instanceConnectionManagerProvider = InstanceConnectionManagerProvider._();

final class InstanceConnectionManagerProvider
    extends
        $FunctionalProvider<
          InstanceConnectionManager,
          InstanceConnectionManager,
          InstanceConnectionManager
        >
    with $Provider<InstanceConnectionManager> {
  InstanceConnectionManagerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'instanceConnectionManagerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$instanceConnectionManagerHash();

  @$internal
  @override
  $ProviderElement<InstanceConnectionManager> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  InstanceConnectionManager create(Ref ref) {
    return instanceConnectionManager(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InstanceConnectionManager value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InstanceConnectionManager>(value),
    );
  }
}

String _$instanceConnectionManagerHash() =>
    r'c4197d45e8a26c88a4dfea9108564fc383d7e16a';
