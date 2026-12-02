// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_management_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The home endpoints of the saved appliance; only used once signed in, i.e.
/// when a client exists.

@ProviderFor(homeManagementSource)
final homeManagementSourceProvider = HomeManagementSourceProvider._();

/// The home endpoints of the saved appliance; only used once signed in, i.e.
/// when a client exists.

final class HomeManagementSourceProvider
    extends
        $FunctionalProvider<
          HomeManagementSource,
          HomeManagementSource,
          HomeManagementSource
        >
    with $Provider<HomeManagementSource> {
  /// The home endpoints of the saved appliance; only used once signed in, i.e.
  /// when a client exists.
  HomeManagementSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeManagementSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeManagementSourceHash();

  @$internal
  @override
  $ProviderElement<HomeManagementSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  HomeManagementSource create(Ref ref) {
    return homeManagementSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HomeManagementSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HomeManagementSource>(value),
    );
  }
}

String _$homeManagementSourceHash() =>
    r'82486c761f2f8085bdbd2565847691d78c956ceb';

/// `GET /homes/:homeId/members`. Personal data: it lives only while the
/// screen shows it and is read again for another home or user.
///
/// A refusal is passed on as it is (an owner-only list is `403
/// HOME_FORBIDDEN` for everybody else) and counts as a doubt about the
/// access to the home.

@ProviderFor(homeMembers)
final homeMembersProvider = HomeMembersFamily._();

/// `GET /homes/:homeId/members`. Personal data: it lives only while the
/// screen shows it and is read again for another home or user.
///
/// A refusal is passed on as it is (an owner-only list is `403
/// HOME_FORBIDDEN` for everybody else) and counts as a doubt about the
/// access to the home.

final class HomeMembersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<HomeMember>>,
          List<HomeMember>,
          FutureOr<List<HomeMember>>
        >
    with $FutureModifier<List<HomeMember>>, $FutureProvider<List<HomeMember>> {
  /// `GET /homes/:homeId/members`. Personal data: it lives only while the
  /// screen shows it and is read again for another home or user.
  ///
  /// A refusal is passed on as it is (an owner-only list is `403
  /// HOME_FORBIDDEN` for everybody else) and counts as a doubt about the
  /// access to the home.
  HomeMembersProvider._({
    required HomeMembersFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'homeMembersProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$homeMembersHash();

  @override
  String toString() {
    return r'homeMembersProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<HomeMember>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<HomeMember>> create(Ref ref) {
    final argument = this.argument as String;
    return homeMembers(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is HomeMembersProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$homeMembersHash() => r'5f995e56b0b8c4a6137952586ad1c7f97150df21';

/// `GET /homes/:homeId/members`. Personal data: it lives only while the
/// screen shows it and is read again for another home or user.
///
/// A refusal is passed on as it is (an owner-only list is `403
/// HOME_FORBIDDEN` for everybody else) and counts as a doubt about the
/// access to the home.

final class HomeMembersFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<HomeMember>>, String> {
  HomeMembersFamily._()
    : super(
        retry: null,
        name: r'homeMembersProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// `GET /homes/:homeId/members`. Personal data: it lives only while the
  /// screen shows it and is read again for another home or user.
  ///
  /// A refusal is passed on as it is (an owner-only list is `403
  /// HOME_FORBIDDEN` for everybody else) and counts as a doubt about the
  /// access to the home.

  HomeMembersProvider call(String homeId) =>
      HomeMembersProvider._(argument: homeId, from: this);

  @override
  String toString() => r'homeMembersProvider';
}

/// Changes of memberships and joining a home. Every call reports to the
/// [CommandGuard] while it runs (the home is not switched under it), never
/// retries, and answers with the failure instead of throwing.

@ProviderFor(homeManagement)
final homeManagementProvider = HomeManagementProvider._();

/// Changes of memberships and joining a home. Every call reports to the
/// [CommandGuard] while it runs (the home is not switched under it), never
/// retries, and answers with the failure instead of throwing.

final class HomeManagementProvider
    extends $FunctionalProvider<HomeManagement, HomeManagement, HomeManagement>
    with $Provider<HomeManagement> {
  /// Changes of memberships and joining a home. Every call reports to the
  /// [CommandGuard] while it runs (the home is not switched under it), never
  /// retries, and answers with the failure instead of throwing.
  HomeManagementProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeManagementProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeManagementHash();

  @$internal
  @override
  $ProviderElement<HomeManagement> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  HomeManagement create(Ref ref) {
    return homeManagement(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HomeManagement value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HomeManagement>(value),
    );
  }
}

String _$homeManagementHash() => r'a9f487b1ba9646ccce118f7e954c98e24df7e9f1';
