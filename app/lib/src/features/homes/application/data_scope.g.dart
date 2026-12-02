// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'data_scope.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The [DataScope] of the session. Every provider of home-dependent data
/// watches it, so a change of home rebuilds them.

@ProviderFor(dataScope)
final dataScopeProvider = DataScopeProvider._();

/// The [DataScope] of the session. Every provider of home-dependent data
/// watches it, so a change of home rebuilds them.

final class DataScopeProvider
    extends $FunctionalProvider<DataScope, DataScope, DataScope>
    with $Provider<DataScope> {
  /// The [DataScope] of the session. Every provider of home-dependent data
  /// watches it, so a change of home rebuilds them.
  DataScopeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dataScopeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dataScopeHash();

  @$internal
  @override
  $ProviderElement<DataScope> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DataScope create(Ref ref) {
    return dataScope(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DataScope value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DataScope>(value),
    );
  }
}

String _$dataScopeHash() => r'a531f78a30b65b81a6ad53fd525f3d97ef0b03ee';

/// A token for reads that outlive their provider's listeners (a `Future`
/// somebody awaits): cancelled only when the home is changed.

@ProviderFor(scopeCancel)
final scopeCancelProvider = ScopeCancelProvider._();

/// A token for reads that outlive their provider's listeners (a `Future`
/// somebody awaits): cancelled only when the home is changed.

final class ScopeCancelProvider
    extends $FunctionalProvider<CancelToken, CancelToken, CancelToken>
    with $Provider<CancelToken> {
  /// A token for reads that outlive their provider's listeners (a `Future`
  /// somebody awaits): cancelled only when the home is changed.
  ScopeCancelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'scopeCancelProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$scopeCancelHash();

  @$internal
  @override
  $ProviderElement<CancelToken> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CancelToken create(Ref ref) {
    return scopeCancel(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CancelToken value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CancelToken>(value),
    );
  }
}

String _$scopeCancelHash() => r'aba9e328e5f92989a945e0534e20f6304bd01816';
