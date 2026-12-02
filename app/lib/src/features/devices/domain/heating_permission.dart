import 'package:gi_home/src/features/homes/domain/home_context.dart';
import 'package:gi_home/src/features/homes/domain/permission_resolver.dart';
import 'package:meta/meta.dart';

/// What the signed-in user may do with the heating of one device (plan §2,
/// §12.8).
///
/// Decided by [PermissionResolver] from the endpoint catalog and the role in
/// the device's home, so the app follows the backend. A refusal from GI Core
/// is still handled: this only decides what is shown.
@immutable
final class HeatingPermission {
  const new({
    required this.canSwitch,
    required this.canSuspend,
    required this.canEditStrategy,
    this.denial,
    this.explainsDenial = false,
  });

  /// The permission of [access] on a device of home [homeId] (`null`: the
  /// active home).
  factory resolve(AccessContext access, {String? homeId}) {
    final switching = access.denial(HomeOperation.switchEntity, homeId: homeId);
    final suspending = access.denial(
      HomeOperation.suspendHeating,
      homeId: homeId,
    );
    final editing = access.denial(HomeOperation.editStrategy, homeId: homeId);
    return HeatingPermission(
      canSwitch: switching == null,
      canSuspend: suspending == null,
      canEditStrategy: editing == null,
      denial: switching ?? suspending ?? editing,
      explainsDenial: access.explainsDenials,
    );
  }

  /// `PUT /devices/:id/entities/:entityId/state`.
  final bool canSwitch;

  /// `PATCH /devices/:id {"heatingSuspended": bool}`.
  final bool canSuspend;

  /// `PATCH /devices/:id/control-strategy`.
  final bool canEditStrategy;

  /// Why something is not allowed; `null` when everything is.
  final PermissionDenial? denial;

  /// Whether the reason is told to the user (a GI Core with homes).
  final bool explainsDenial;

  /// Whether any heating control is shown. Otherwise the controls are
  /// hidden and the view-only hint is displayed instead.
  bool get canControl => canSwitch || canSuspend || canEditStrategy;

  bool get isViewOnly => !canControl;
}
