// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connection_router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The router of the instance in use; `null` unless it has both ways.

@ProviderFor(connectionRouter)
final connectionRouterProvider = ConnectionRouterProvider._();

/// The router of the instance in use; `null` unless it has both ways.

final class ConnectionRouterProvider
    extends
        $FunctionalProvider<
          ConnectionRouter?,
          ConnectionRouter?,
          ConnectionRouter?
        >
    with $Provider<ConnectionRouter?> {
  /// The router of the instance in use; `null` unless it has both ways.
  ConnectionRouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'connectionRouterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$connectionRouterHash();

  @$internal
  @override
  $ProviderElement<ConnectionRouter?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ConnectionRouter? create(Ref ref) {
    return connectionRouter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConnectionRouter? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConnectionRouter?>(value),
    );
  }
}

String _$connectionRouterHash() => r'6ce14463b3328c4885a0893845f844c8e40a684e';

/// [ConnectionRouter.state] of the instance in use; `null` when it has one
/// way only.

@ProviderFor(ActiveRoute)
final activeRouteProvider = ActiveRouteProvider._();

/// [ConnectionRouter.state] of the instance in use; `null` when it has one
/// way only.
final class ActiveRouteProvider
    extends $NotifierProvider<ActiveRoute, RouteState?> {
  /// [ConnectionRouter.state] of the instance in use; `null` when it has one
  /// way only.
  ActiveRouteProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeRouteProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeRouteHash();

  @$internal
  @override
  ActiveRoute create() => ActiveRoute();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RouteState? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RouteState?>(value),
    );
  }
}

String _$activeRouteHash() => r'8bedfdd0be721a590a6841cc6868d67b0018ff85';

/// [ConnectionRouter.state] of the instance in use; `null` when it has one
/// way only.

abstract class _$ActiveRoute extends $Notifier<RouteState?> {
  RouteState? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RouteState?, RouteState?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RouteState?, RouteState?>,
              RouteState?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Changes whenever the event stream has to be opened again; `null` while it
/// cannot be used (GI Cloud does not carry it).

@ProviderFor(HomeStreamKey)
final homeStreamKeyProvider = HomeStreamKeyProvider._();

/// Changes whenever the event stream has to be opened again; `null` while it
/// cannot be used (GI Cloud does not carry it).
final class HomeStreamKeyProvider
    extends $NotifierProvider<HomeStreamKey, String?> {
  /// Changes whenever the event stream has to be opened again; `null` while it
  /// cannot be used (GI Cloud does not carry it).
  HomeStreamKeyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeStreamKeyProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeStreamKeyHash();

  @$internal
  @override
  HomeStreamKey create() => HomeStreamKey();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$homeStreamKeyHash() => r'd2162e01794249ba9185937e9b6e5b1fceb2701e';

/// Changes whenever the event stream has to be opened again; `null` while it
/// cannot be used (GI Cloud does not carry it).

abstract class _$HomeStreamKey extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
