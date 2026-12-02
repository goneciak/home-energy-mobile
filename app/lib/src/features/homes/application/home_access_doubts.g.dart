// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_access_doubts.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Collects refusals that call for reading the homes again: `HOME_FORBIDDEN`,
/// `HOME_NOT_FOUND`, `HTTP_403` and `DEVICE_NOT_FOUND` (for the open
/// device). It only records them; `HomeContextNotifier` decides when to ask.

@ProviderFor(HomeAccessDoubts)
final homeAccessDoubtsProvider = HomeAccessDoubtsProvider._();

/// Collects refusals that call for reading the homes again: `HOME_FORBIDDEN`,
/// `HOME_NOT_FOUND`, `HTTP_403` and `DEVICE_NOT_FOUND` (for the open
/// device). It only records them; `HomeContextNotifier` decides when to ask.
final class HomeAccessDoubtsProvider
    extends $NotifierProvider<HomeAccessDoubts, AccessDoubt?> {
  /// Collects refusals that call for reading the homes again: `HOME_FORBIDDEN`,
  /// `HOME_NOT_FOUND`, `HTTP_403` and `DEVICE_NOT_FOUND` (for the open
  /// device). It only records them; `HomeContextNotifier` decides when to ask.
  HomeAccessDoubtsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeAccessDoubtsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeAccessDoubtsHash();

  @$internal
  @override
  HomeAccessDoubts create() => HomeAccessDoubts();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AccessDoubt? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AccessDoubt?>(value),
    );
  }
}

String _$homeAccessDoubtsHash() => r'f0306889b72b3f9e2cd914df898bdea038f53e9a';

/// Collects refusals that call for reading the homes again: `HOME_FORBIDDEN`,
/// `HOME_NOT_FOUND`, `HTTP_403` and `DEVICE_NOT_FOUND` (for the open
/// device). It only records them; `HomeContextNotifier` decides when to ask.

abstract class _$HomeAccessDoubts extends $Notifier<AccessDoubt?> {
  AccessDoubt? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AccessDoubt?, AccessDoubt?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AccessDoubt?, AccessDoubt?>,
              AccessDoubt?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
