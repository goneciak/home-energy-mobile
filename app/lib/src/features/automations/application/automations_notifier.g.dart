// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'automations_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Why the automations are not shown, or `null` when they are: OWNER and
/// ADMIN, with access to the active home on a GI Core with homes. Nothing in
/// this feature calls GI Core without it.

@ProviderFor(automationsDenial)
final automationsDenialProvider = AutomationsDenialProvider._();

/// Why the automations are not shown, or `null` when they are: OWNER and
/// ADMIN, with access to the active home on a GI Core with homes. Nothing in
/// this feature calls GI Core without it.

final class AutomationsDenialProvider
    extends
        $FunctionalProvider<
          PermissionDenial?,
          PermissionDenial?,
          PermissionDenial?
        >
    with $Provider<PermissionDenial?> {
  /// Why the automations are not shown, or `null` when they are: OWNER and
  /// ADMIN, with access to the active home on a GI Core with homes. Nothing in
  /// this feature calls GI Core without it.
  AutomationsDenialProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'automationsDenialProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$automationsDenialHash();

  @$internal
  @override
  $ProviderElement<PermissionDenial?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PermissionDenial? create(Ref ref) {
    return automationsDenial(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PermissionDenial? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PermissionDenial?>(value),
    );
  }
}

String _$automationsDenialHash() => r'1e205d32525a630753d91dabeefccfd50ba1c429';

/// Whether the automations may be read.

@ProviderFor(automationsAllowed)
final automationsAllowedProvider = AutomationsAllowedProvider._();

/// Whether the automations may be read.

final class AutomationsAllowedProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the automations may be read.
  AutomationsAllowedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'automationsAllowedProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$automationsAllowedHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return automationsAllowed(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$automationsAllowedHash() =>
    r'c0532090a7437548cf0e71b155a9d6935d1236f6';

/// Why the rules of home [homeId] may not be switched or deleted, or `null`.

@ProviderFor(automationManageDenial)
final automationManageDenialProvider = AutomationManageDenialFamily._();

/// Why the rules of home [homeId] may not be switched or deleted, or `null`.

final class AutomationManageDenialProvider
    extends
        $FunctionalProvider<
          PermissionDenial?,
          PermissionDenial?,
          PermissionDenial?
        >
    with $Provider<PermissionDenial?> {
  /// Why the rules of home [homeId] may not be switched or deleted, or `null`.
  AutomationManageDenialProvider._({
    required AutomationManageDenialFamily super.from,
    required String? super.argument,
  }) : super(
         retry: null,
         name: r'automationManageDenialProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$automationManageDenialHash();

  @override
  String toString() {
    return r'automationManageDenialProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<PermissionDenial?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PermissionDenial? create(Ref ref) {
    final argument = this.argument as String?;
    return automationManageDenial(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PermissionDenial? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PermissionDenial?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AutomationManageDenialProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$automationManageDenialHash() =>
    r'dd6649ed9e2b777d3b51eb5c986ef595619ec554';

/// Why the rules of home [homeId] may not be switched or deleted, or `null`.

final class AutomationManageDenialFamily extends $Family
    with $FunctionalFamilyOverride<PermissionDenial?, String?> {
  AutomationManageDenialFamily._()
    : super(
        retry: null,
        name: r'automationManageDenialProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Why the rules of home [homeId] may not be switched or deleted, or `null`.

  AutomationManageDenialProvider call(String? homeId) =>
      AutomationManageDenialProvider._(argument: homeId, from: this);

  @override
  String toString() => r'automationManageDenialProvider';
}

/// `GET /automations` (OWNER, ADMIN only; empty and silent otherwise).
/// Every change comes from the server: a row is replaced by the one the
/// `PATCH` answers, a deleted one is removed after the 200.

@ProviderFor(AutomationsNotifier)
final automationsProvider = AutomationsNotifierProvider._();

/// `GET /automations` (OWNER, ADMIN only; empty and silent otherwise).
/// Every change comes from the server: a row is replaced by the one the
/// `PATCH` answers, a deleted one is removed after the 200.
final class AutomationsNotifierProvider
    extends $AsyncNotifierProvider<AutomationsNotifier, List<Automation>> {
  /// `GET /automations` (OWNER, ADMIN only; empty and silent otherwise).
  /// Every change comes from the server: a row is replaced by the one the
  /// `PATCH` answers, a deleted one is removed after the 200.
  AutomationsNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'automationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$automationsNotifierHash();

  @$internal
  @override
  AutomationsNotifier create() => AutomationsNotifier();
}

String _$automationsNotifierHash() =>
    r'3a910c33ef0e54ce65b071d67445caeb0e9f49a0';

/// `GET /automations` (OWNER, ADMIN only; empty and silent otherwise).
/// Every change comes from the server: a row is replaced by the one the
/// `PATCH` answers, a deleted one is removed after the 200.

abstract class _$AutomationsNotifier extends $AsyncNotifier<List<Automation>> {
  FutureOr<List<Automation>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<List<Automation>>, List<Automation>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Automation>>, List<Automation>>,
              AsyncValue<List<Automation>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The writes of the automations screen: the ids of the rules with a write
/// in flight (their controls are disabled), and the writes themselves.
/// Never retried, queued or optimistic.

@ProviderFor(AutomationActions)
final automationActionsProvider = AutomationActionsProvider._();

/// The writes of the automations screen: the ids of the rules with a write
/// in flight (their controls are disabled), and the writes themselves.
/// Never retried, queued or optimistic.
final class AutomationActionsProvider
    extends $NotifierProvider<AutomationActions, Set<String>> {
  /// The writes of the automations screen: the ids of the rules with a write
  /// in flight (their controls are disabled), and the writes themselves.
  /// Never retried, queued or optimistic.
  AutomationActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'automationActionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$automationActionsHash();

  @$internal
  @override
  AutomationActions create() => AutomationActions();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<String>>(value),
    );
  }
}

String _$automationActionsHash() => r'cb31fb40f34a70f0f1f6c5d127183e316ad2ef5e';

/// The writes of the automations screen: the ids of the rules with a write
/// in flight (their controls are disabled), and the writes themselves.
/// Never retried, queued or optimistic.

abstract class _$AutomationActions extends $Notifier<Set<String>> {
  Set<String> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Set<String>, Set<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<String>, Set<String>>,
              Set<String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Names and units of the entities rules refer to by id, read best-effort
/// from the device details (`GET /devices`, `GET /devices/:id`) for the
/// descriptions. Empty for other roles and on any failure; rules then
/// name the item as unknown rather than guess.

@ProviderFor(automationEntityNames)
final automationEntityNamesProvider = AutomationEntityNamesProvider._();

/// Names and units of the entities rules refer to by id, read best-effort
/// from the device details (`GET /devices`, `GET /devices/:id`) for the
/// descriptions. Empty for other roles and on any failure; rules then
/// name the item as unknown rather than guess.

final class AutomationEntityNamesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, EntityInfo>>,
          Map<String, EntityInfo>,
          FutureOr<Map<String, EntityInfo>>
        >
    with
        $FutureModifier<Map<String, EntityInfo>>,
        $FutureProvider<Map<String, EntityInfo>> {
  /// Names and units of the entities rules refer to by id, read best-effort
  /// from the device details (`GET /devices`, `GET /devices/:id`) for the
  /// descriptions. Empty for other roles and on any failure; rules then
  /// name the item as unknown rather than guess.
  AutomationEntityNamesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'automationEntityNamesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$automationEntityNamesHash();

  @$internal
  @override
  $FutureProviderElement<Map<String, EntityInfo>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<String, EntityInfo>> create(Ref ref) {
    return automationEntityNames(ref);
  }
}

String _$automationEntityNamesHash() =>
    r'7e8751b33444962d007f765eb2b02300a4a0c80d';
