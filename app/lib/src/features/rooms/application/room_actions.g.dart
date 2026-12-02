// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'room_actions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the signed-in user may create rooms in the active home (on a GI
/// Core without homes: OWNER and ADMIN). Nothing here calls GI Core without
/// it, and without it no edit control is shown.

@ProviderFor(roomsManageAllowed)
final roomsManageAllowedProvider = RoomsManageAllowedProvider._();

/// Whether the signed-in user may create rooms in the active home (on a GI
/// Core without homes: OWNER and ADMIN). Nothing here calls GI Core without
/// it, and without it no edit control is shown.

final class RoomsManageAllowedProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the signed-in user may create rooms in the active home (on a GI
  /// Core without homes: OWNER and ADMIN). Nothing here calls GI Core without
  /// it, and without it no edit control is shown.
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
    r'e16402b3f057513ce029bedba768f484728331e2';

/// Whether a room of home [homeId] may be renamed.

@ProviderFor(roomEditAllowed)
final roomEditAllowedProvider = RoomEditAllowedFamily._();

/// Whether a room of home [homeId] may be renamed.

final class RoomEditAllowedProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether a room of home [homeId] may be renamed.
  RoomEditAllowedProvider._({
    required RoomEditAllowedFamily super.from,
    required String? super.argument,
  }) : super(
         retry: null,
         name: r'roomEditAllowedProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$roomEditAllowedHash();

  @override
  String toString() {
    return r'roomEditAllowedProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    final argument = this.argument as String?;
    return roomEditAllowed(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RoomEditAllowedProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$roomEditAllowedHash() => r'561cbe2dcb2396288c4f48edd41948d54a7591f2';

/// Whether a room of home [homeId] may be renamed.

final class RoomEditAllowedFamily extends $Family
    with $FunctionalFamilyOverride<bool, String?> {
  RoomEditAllowedFamily._()
    : super(
        retry: null,
        name: r'roomEditAllowedProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Whether a room of home [homeId] may be renamed.

  RoomEditAllowedProvider call(String? homeId) =>
      RoomEditAllowedProvider._(argument: homeId, from: this);

  @override
  String toString() => r'roomEditAllowedProvider';
}

/// Whether a device of home [homeId] may be moved to another room.

@ProviderFor(deviceMoveAllowed)
final deviceMoveAllowedProvider = DeviceMoveAllowedFamily._();

/// Whether a device of home [homeId] may be moved to another room.

final class DeviceMoveAllowedProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether a device of home [homeId] may be moved to another room.
  DeviceMoveAllowedProvider._({
    required DeviceMoveAllowedFamily super.from,
    required String? super.argument,
  }) : super(
         retry: null,
         name: r'deviceMoveAllowedProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$deviceMoveAllowedHash();

  @override
  String toString() {
    return r'deviceMoveAllowedProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    final argument = this.argument as String?;
    return deviceMoveAllowed(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DeviceMoveAllowedProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$deviceMoveAllowedHash() => r'7c9864b4e84532bbbb4c30b818e5c6b97cc4efa8';

/// Whether a device of home [homeId] may be moved to another room.

final class DeviceMoveAllowedFamily extends $Family
    with $FunctionalFamilyOverride<bool, String?> {
  DeviceMoveAllowedFamily._()
    : super(
        retry: null,
        name: r'deviceMoveAllowedProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Whether a device of home [homeId] may be moved to another room.

  DeviceMoveAllowedProvider call(String? homeId) =>
      DeviceMoveAllowedProvider._(argument: homeId, from: this);

  @override
  String toString() => r'deviceMoveAllowedProvider';
}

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

String _$roomActionsHash() => r'96b66835661b9bbe7380053c58e39a47e3bf4aab';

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
