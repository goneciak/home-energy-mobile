// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appliance_profile_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(instanceStore)
final instanceStoreProvider = InstanceStoreProvider._();

final class InstanceStoreProvider
    extends $FunctionalProvider<InstanceStore, InstanceStore, InstanceStore>
    with $Provider<InstanceStore> {
  InstanceStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'instanceStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$instanceStoreHash();

  @$internal
  @override
  $ProviderElement<InstanceStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  InstanceStore create(Ref ref) {
    return instanceStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InstanceStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InstanceStore>(value),
    );
  }
}

String _$instanceStoreHash() => r'ef26c2a410a082dfc273547adb4b7e10f207e077';

/// The saved GI Home instances. Demo mode never changes them.
///
/// Switching and removing go through `InstanceConnectionManager`, which also
/// takes care of sessions and cached data.

@ProviderFor(SavedInstances)
final savedInstancesProvider = SavedInstancesProvider._();

/// The saved GI Home instances. Demo mode never changes them.
///
/// Switching and removing go through `InstanceConnectionManager`, which also
/// takes care of sessions and cached data.
final class SavedInstancesProvider
    extends $NotifierProvider<SavedInstances, InstanceRegistry> {
  /// The saved GI Home instances. Demo mode never changes them.
  ///
  /// Switching and removing go through `InstanceConnectionManager`, which also
  /// takes care of sessions and cached data.
  SavedInstancesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'savedInstancesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$savedInstancesHash();

  @$internal
  @override
  SavedInstances create() => SavedInstances();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InstanceRegistry value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InstanceRegistry>(value),
    );
  }
}

String _$savedInstancesHash() => r'65fc8614b797e847e3edafd5672bfa56a441cb21';

/// The saved GI Home instances. Demo mode never changes them.
///
/// Switching and removing go through `InstanceConnectionManager`, which also
/// takes care of sessions and cached data.

abstract class _$SavedInstances extends $Notifier<InstanceRegistry> {
  InstanceRegistry build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<InstanceRegistry, InstanceRegistry>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<InstanceRegistry, InstanceRegistry>,
              InstanceRegistry,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The GI Home in use (the active one of [savedInstancesProvider]); `null`
/// until the user connects.
///
/// In demo mode it is the demo appliance's profile, held in memory: changes
/// are never stored, and the saved instances are left as they were.
///
/// Updates that answer a request name the instance it was sent to
/// (`profileId`): after a switch they never touch the one now in use.

@ProviderFor(ApplianceProfileNotifier)
final applianceProfileProvider = ApplianceProfileNotifierProvider._();

/// The GI Home in use (the active one of [savedInstancesProvider]); `null`
/// until the user connects.
///
/// In demo mode it is the demo appliance's profile, held in memory: changes
/// are never stored, and the saved instances are left as they were.
///
/// Updates that answer a request name the instance it was sent to
/// (`profileId`): after a switch they never touch the one now in use.
final class ApplianceProfileNotifierProvider
    extends $NotifierProvider<ApplianceProfileNotifier, ApplianceProfile?> {
  /// The GI Home in use (the active one of [savedInstancesProvider]); `null`
  /// until the user connects.
  ///
  /// In demo mode it is the demo appliance's profile, held in memory: changes
  /// are never stored, and the saved instances are left as they were.
  ///
  /// Updates that answer a request name the instance it was sent to
  /// (`profileId`): after a switch they never touch the one now in use.
  ApplianceProfileNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'applianceProfileProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$applianceProfileNotifierHash();

  @$internal
  @override
  ApplianceProfileNotifier create() => ApplianceProfileNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ApplianceProfile? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ApplianceProfile?>(value),
    );
  }
}

String _$applianceProfileNotifierHash() =>
    r'dc55dde38c36ef430df428ada56584f65db4c894';

/// The GI Home in use (the active one of [savedInstancesProvider]); `null`
/// until the user connects.
///
/// In demo mode it is the demo appliance's profile, held in memory: changes
/// are never stored, and the saved instances are left as they were.
///
/// Updates that answer a request name the instance it was sent to
/// (`profileId`): after a switch they never touch the one now in use.

abstract class _$ApplianceProfileNotifier extends $Notifier<ApplianceProfile?> {
  ApplianceProfile? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ApplianceProfile?, ApplianceProfile?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ApplianceProfile?, ApplianceProfile?>,
              ApplianceProfile?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
