// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'room_actions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the signed-in role may create and rename rooms and move devices
/// between them (OWNER and ADMIN). Nothing here calls GI Core without it,
/// so USER never causes a 403, and USER sees no edit control.

@ProviderFor(roomsManageAllowed)
final roomsManageAllowedProvider = RoomsManageAllowedProvider._();

/// Whether the signed-in role may create and rename rooms and move devices
/// between them (OWNER and ADMIN). Nothing here calls GI Core without it,
/// so USER never causes a 403, and USER sees no edit control.

final class RoomsManageAllowedProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the signed-in role may create and rename rooms and move devices
  /// between them (OWNER and ADMIN). Nothing here calls GI Core without it,
  /// so USER never causes a 403, and USER sees no edit control.
  RoomsManageAllowedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'roomsManageAllowedProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$roomsManageAllowedHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return roomsManageAllowed(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$roomsManageAllowedHash() =>
    r'7173916beb91996ede19d5a19beaf794ceb1b34d';

/// The room writes (plan §4.3, v1.1): create, rename and moving a device to
/// a room. The state is whether a write is in flight; a second one is
/// ignored meanwhile. The form and the picker watch it while they are open,
/// which keeps it alive across the request.
///
/// Never optimistic, retried or queued: what the screens show is read back
/// from GI Core after a 2xx (the rooms, the device list and, when open, the
/// device). None of these writes touches heating, so they need no
/// confirmation step beyond the form itself.

@ProviderFor(RoomActions)
final roomActionsProvider = RoomActionsProvider._();

/// The room writes (plan §4.3, v1.1): create, rename and moving a device to
/// a room. The state is whether a write is in flight; a second one is
/// ignored meanwhile. The form and the picker watch it while they are open,
/// which keeps it alive across the request.
///
/// Never optimistic, retried or queued: what the screens show is read back
/// from GI Core after a 2xx (the rooms, the device list and, when open, the
/// device). None of these writes touches heating, so they need no
/// confirmation step beyond the form itself.
final class RoomActionsProvider extends $NotifierProvider<RoomActions, bool> {
  /// The room writes (plan §4.3, v1.1): create, rename and moving a device to
  /// a room. The state is whether a write is in flight; a second one is
  /// ignored meanwhile. The form and the picker watch it while they are open,
  /// which keeps it alive across the request.
  ///
  /// Never optimistic, retried or queued: what the screens show is read back
  /// from GI Core after a 2xx (the rooms, the device list and, when open, the
  /// device). None of these writes touches heating, so they need no
  /// confirmation step beyond the form itself.
  RoomActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'roomActionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$roomActionsHash();

  @$internal
  @override
  RoomActions create() => RoomActions();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$roomActionsHash() => r'4b75b5f7929b98dc2fde168e2982fa72a4016eda';

/// The room writes (plan §4.3, v1.1): create, rename and moving a device to
/// a room. The state is whether a write is in flight; a second one is
/// ignored meanwhile. The form and the picker watch it while they are open,
/// which keeps it alive across the request.
///
/// Never optimistic, retried or queued: what the screens show is read back
/// from GI Core after a 2xx (the rooms, the device list and, when open, the
/// device). None of these writes touches heating, so they need no
/// confirmation step beyond the form itself.

abstract class _$RoomActions extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
