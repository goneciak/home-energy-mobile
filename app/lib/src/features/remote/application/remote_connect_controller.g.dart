// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'remote_connect_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// "Connect remotely (GI Cloud)": cloud sign-in, choice of the appliance,
/// the same probe and confirmation as in the home network. The password goes
/// to GI Cloud once and is kept nowhere; nothing is saved before
/// [confirm].

@ProviderFor(RemoteConnectController)
final remoteConnectControllerProvider = RemoteConnectControllerProvider._();

/// "Connect remotely (GI Cloud)": cloud sign-in, choice of the appliance,
/// the same probe and confirmation as in the home network. The password goes
/// to GI Cloud once and is kept nowhere; nothing is saved before
/// [confirm].
final class RemoteConnectControllerProvider
    extends $NotifierProvider<RemoteConnectController, RemoteConnectState> {
  /// "Connect remotely (GI Cloud)": cloud sign-in, choice of the appliance,
  /// the same probe and confirmation as in the home network. The password goes
  /// to GI Cloud once and is kept nowhere; nothing is saved before
  /// [confirm].
  RemoteConnectControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'remoteConnectControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$remoteConnectControllerHash();

  @$internal
  @override
  RemoteConnectController create() => RemoteConnectController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RemoteConnectState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RemoteConnectState>(value),
    );
  }
}

String _$remoteConnectControllerHash() =>
    r'a4da3fc6404766388f744acdc46e75453e173dc7';

/// "Connect remotely (GI Cloud)": cloud sign-in, choice of the appliance,
/// the same probe and confirmation as in the home network. The password goes
/// to GI Cloud once and is kept nowhere; nothing is saved before
/// [confirm].

abstract class _$RemoteConnectController extends $Notifier<RemoteConnectState> {
  RemoteConnectState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RemoteConnectState, RemoteConnectState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RemoteConnectState, RemoteConnectState>,
              RemoteConnectState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
