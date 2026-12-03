// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cloud_sign_in_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Signing in to GI Cloud again for the instance in use. The GI Home session
/// stays as it is.

@ProviderFor(CloudSignInController)
final cloudSignInControllerProvider = CloudSignInControllerProvider._();

/// Signing in to GI Cloud again for the instance in use. The GI Home session
/// stays as it is.
final class CloudSignInControllerProvider
    extends $NotifierProvider<CloudSignInController, AsyncValue<void>> {
  /// Signing in to GI Cloud again for the instance in use. The GI Home session
  /// stays as it is.
  CloudSignInControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cloudSignInControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cloudSignInControllerHash();

  @$internal
  @override
  CloudSignInController create() => CloudSignInController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$cloudSignInControllerHash() =>
    r'5cba5fd7af694e3229cdc8598c2a39f62eaddb0c';

/// Signing in to GI Cloud again for the instance in use. The GI Home session
/// stays as it is.

abstract class _$CloudSignInController extends $Notifier<AsyncValue<void>> {
  AsyncValue<void> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, AsyncValue<void>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, AsyncValue<void>>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
