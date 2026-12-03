// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'remote_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Transport of the GI Cloud calls; `null` is the network. Overridden in
/// tests.

@ProviderFor(cloudHttpClientAdapter)
final cloudHttpClientAdapterProvider = CloudHttpClientAdapterProvider._();

/// Transport of the GI Cloud calls; `null` is the network. Overridden in
/// tests.

final class CloudHttpClientAdapterProvider
    extends
        $FunctionalProvider<
          HttpClientAdapter?,
          HttpClientAdapter?,
          HttpClientAdapter?
        >
    with $Provider<HttpClientAdapter?> {
  /// Transport of the GI Cloud calls; `null` is the network. Overridden in
  /// tests.
  CloudHttpClientAdapterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cloudHttpClientAdapterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cloudHttpClientAdapterHash();

  @$internal
  @override
  $ProviderElement<HttpClientAdapter?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  HttpClientAdapter? create(Ref ref) {
    return cloudHttpClientAdapter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HttpClientAdapter? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HttpClientAdapter?>(value),
    );
  }
}

String _$cloudHttpClientAdapterHash() =>
    r'ad97fcc22b4f33520b74ad5f08a0b6b1915929d9';

@ProviderFor(remoteSessions)
final remoteSessionsProvider = RemoteSessionsProvider._();

final class RemoteSessionsProvider
    extends $FunctionalProvider<RemoteSessions, RemoteSessions, RemoteSessions>
    with $Provider<RemoteSessions> {
  RemoteSessionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'remoteSessionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$remoteSessionsHash();

  @$internal
  @override
  $ProviderElement<RemoteSessions> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  RemoteSessions create(Ref ref) {
    return remoteSessions(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RemoteSessions value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RemoteSessions>(value),
    );
  }
}

String _$remoteSessionsHash() => r'1712ddbc52d6b19797180e41d2b6d624a00346dc';

@ProviderFor(consoleAddressStore)
final consoleAddressStoreProvider = ConsoleAddressStoreProvider._();

final class ConsoleAddressStoreProvider
    extends
        $FunctionalProvider<
          ConsoleAddressStore,
          ConsoleAddressStore,
          ConsoleAddressStore
        >
    with $Provider<ConsoleAddressStore> {
  ConsoleAddressStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'consoleAddressStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$consoleAddressStoreHash();

  @$internal
  @override
  $ProviderElement<ConsoleAddressStore> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ConsoleAddressStore create(Ref ref) {
    return consoleAddressStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConsoleAddressStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConsoleAddressStore>(value),
    );
  }
}

String _$consoleAddressStoreHash() =>
    r'846d167cc0884d4042d9e826fb391110867d5bf4';

/// The remote session of the instance in use; `null` for one in the home
/// network.

@ProviderFor(activeRemoteSession)
final activeRemoteSessionProvider = ActiveRemoteSessionProvider._();

/// The remote session of the instance in use; `null` for one in the home
/// network.

final class ActiveRemoteSessionProvider
    extends
        $FunctionalProvider<
          RemoteAccessSession?,
          RemoteAccessSession?,
          RemoteAccessSession?
        >
    with $Provider<RemoteAccessSession?> {
  /// The remote session of the instance in use; `null` for one in the home
  /// network.
  ActiveRemoteSessionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeRemoteSessionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeRemoteSessionHash();

  @$internal
  @override
  $ProviderElement<RemoteAccessSession?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RemoteAccessSession? create(Ref ref) {
    return activeRemoteSession(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RemoteAccessSession? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RemoteAccessSession?>(value),
    );
  }
}

String _$activeRemoteSessionHash() =>
    r'264f8315ce8379f75ca9823068399cfa0e97a6d4';

/// [RemoteAccessSession.state] of the instance in use; `null` for one in the
/// home network. An expired stored sign-in is noticed right away.

@ProviderFor(ActiveRemoteState)
final activeRemoteStateProvider = ActiveRemoteStateProvider._();

/// [RemoteAccessSession.state] of the instance in use; `null` for one in the
/// home network. An expired stored sign-in is noticed right away.
final class ActiveRemoteStateProvider
    extends $NotifierProvider<ActiveRemoteState, RemoteAccessState?> {
  /// [RemoteAccessSession.state] of the instance in use; `null` for one in the
  /// home network. An expired stored sign-in is noticed right away.
  ActiveRemoteStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeRemoteStateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeRemoteStateHash();

  @$internal
  @override
  ActiveRemoteState create() => ActiveRemoteState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RemoteAccessState? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RemoteAccessState?>(value),
    );
  }
}

String _$activeRemoteStateHash() => r'ad9d09d4ec2832e862f18324d84ed51d7cac8336';

/// [RemoteAccessSession.state] of the instance in use; `null` for one in the
/// home network. An expired stored sign-in is noticed right away.

abstract class _$ActiveRemoteState extends $Notifier<RemoteAccessState?> {
  RemoteAccessState? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RemoteAccessState?, RemoteAccessState?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RemoteAccessState?, RemoteAccessState?>,
              RemoteAccessState?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
