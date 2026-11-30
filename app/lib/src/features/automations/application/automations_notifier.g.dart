// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'automations_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the signed-in role may use the automation endpoints (OWNER and
/// ADMIN). Nothing in this feature calls GI Core without it, so USER and
/// SERVICE never cause a 403.

@ProviderFor(automationsAllowed)
final automationsAllowedProvider = AutomationsAllowedProvider._();

/// Whether the signed-in role may use the automation endpoints (OWNER and
/// ADMIN). Nothing in this feature calls GI Core without it, so USER and
/// SERVICE never cause a 403.

final class AutomationsAllowedProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the signed-in role may use the automation endpoints (OWNER and
  /// ADMIN). Nothing in this feature calls GI Core without it, so USER and
  /// SERVICE never cause a 403.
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
    r'07f7992641101b48a9375cae0bcefbf5055607c1';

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
    r'119955049668c49eb1dca072e1840e435235a8d3';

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

String _$automationActionsHash() => r'45c6ad66d1867f93b7da345387a8bb2147b95585';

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
    r'53b7e51cca61ca65cef0e9220ff914d25113ffb1';
