// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_store_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Where the home choice and the cached homes are kept: the phone, or memory
/// in demo mode, which starts in the home its user owns.

@ProviderFor(homeStore)
final homeStoreProvider = HomeStoreProvider._();

/// Where the home choice and the cached homes are kept: the phone, or memory
/// in demo mode, which starts in the home its user owns.

final class HomeStoreProvider
    extends $FunctionalProvider<HomeStore, HomeStore, HomeStore>
    with $Provider<HomeStore> {
  /// Where the home choice and the cached homes are kept: the phone, or memory
  /// in demo mode, which starts in the home its user owns.
  HomeStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeStoreHash();

  @$internal
  @override
  $ProviderElement<HomeStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  HomeStore create(Ref ref) {
    return homeStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HomeStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HomeStore>(value),
    );
  }
}

String _$homeStoreHash() => r'd00d7ff34b54b7fee49e16ab61322c8df5f52133';
