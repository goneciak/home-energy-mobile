import 'package:gi_core_api/gi_core_api.dart';

/// What a user may do in one home, by their role there.
enum HomePermission {
  read,
  diagnostics,
  control,
  manageDevices,
  manageMembers,
  adminHome,
}

/// An action of the app that depends on the user's roles. Each one names the
/// endpoint whose catalog roles form the instance gate, and the permission it
/// needs in the home the resource belongs to.
enum HomeOperation {
  readDevices(GiEndpoints.devicesList, HomePermission.read),
  readHistory(GiEndpoints.entityHistory, HomePermission.read),
  readBoiler(GiEndpoints.boilerConfig, HomePermission.read),
  readEvents(GiEndpoints.deviceEvents, HomePermission.read),
  readSchedules(GiEndpoints.schedulesList, HomePermission.read),
  readWeather(GiEndpoints.weatherCurrent, HomePermission.read),

  /// Asking GI Core for new weather: it only needs to read the home.
  refreshWeather(GiEndpoints.weatherRefresh, HomePermission.read, write: true),
  switchEntity(GiEndpoints.setSwitchState, HomePermission.control),
  createSchedule(GiEndpoints.scheduleCreate, HomePermission.control),
  updateSchedule(GiEndpoints.scheduleUpdate, HomePermission.control),
  deleteSchedule(GiEndpoints.scheduleRemove, HomePermission.control),
  suspendHeating(GiEndpoints.updateDevice, HomePermission.manageDevices),
  editStrategy(GiEndpoints.updateControlStrategy, HomePermission.manageDevices),
  moveDevice(GiEndpoints.updateDevice, HomePermission.manageDevices),
  createRoom(GiEndpoints.roomsCreate, HomePermission.manageDevices),
  editRoom(GiEndpoints.roomsUpdate, HomePermission.manageDevices),
  readAutomations(GiEndpoints.automationsList, HomePermission.read),
  setAutomationEnabled(
    GiEndpoints.automationsSetEnabled,
    HomePermission.manageDevices,
  ),
  deleteAutomation(GiEndpoints.automationsDelete, HomePermission.manageDevices),

  renameHome(GiEndpoints.homeRename, HomePermission.adminHome),
  pairDevice(GiEndpoints.devicePairingClaim, HomePermission.manageDevices),
  unpairDevice(GiEndpoints.deviceUnpair, HomePermission.manageDevices),

  /// Moving a device to another home: asked once for the home of the device
  /// and once for the target.
  transferDevice(GiEndpoints.deviceHomeAssign, HomePermission.manageDevices),

  /// The members of a home: only its owners may read them.
  readMembers(
    GiEndpoints.homeMembers,
    HomePermission.manageMembers,
    write: false,
  ),
  changeMemberRole(GiEndpoints.memberRoleChange, HomePermission.manageMembers),
  removeMember(GiEndpoints.memberRemove, HomePermission.manageMembers),

  /// Leaving a home: GI Core lets any member remove themselves.
  leaveHome(GiEndpoints.memberRemove, HomePermission.read, write: true);

  // A private named parameter cannot be an initializing formal.
  // ignore: prefer_initializing_formals
  new(this.endpoint, this.permission, {bool? write}) : _write = write;

  final Endpoint endpoint;
  final HomePermission permission;
  final bool? _write;

  /// Whether the operation changes something on GI Core.
  bool get isWrite =>
      _write ??
      (permission == HomePermission.control ||
          permission == HomePermission.manageDevices ||
          permission == HomePermission.manageMembers ||
          permission == HomePermission.adminHome);
}

/// Why an operation is not offered.
enum PermissionDenial {
  /// The role of the account on this GI Core does not allow it.
  instanceRole,

  /// The role of the user in the home does not allow it.
  homeRole,

  /// Whether the home allows it is not known (yet), so nothing is changed.
  unconfirmed,
}

/// The one place that decides what the app offers. It never replaces the
/// authorization of GI Core, which checks every request.
abstract final class PermissionResolver {
  /// What each home role grants; an unknown role (or no relation to the
  /// home) grants nothing.
  static Set<HomePermission> permissionsOf(HomeRole role) => switch (role) {
    HomeRole.owner => const {
      HomePermission.read,
      HomePermission.diagnostics,
      HomePermission.control,
      HomePermission.manageDevices,
      HomePermission.manageMembers,
      HomePermission.adminHome,
    },
    HomeRole.member => const {
      HomePermission.read,
      HomePermission.diagnostics,
      HomePermission.control,
    },
    HomeRole.viewer => const {HomePermission.read},
    HomeRole.service => const {HomePermission.read, HomePermission.diagnostics},
    HomeRole.unknown => const {},
  };

  /// Why [operation] is not offered, or `null` when it is.
  ///
  /// [instanceRole] is `null` while nobody is signed in. [homeRole] is the
  /// role in the home the resource belongs to: `null` while it is not known,
  /// [HomeRole.unknown] when the user has no relation to that home.
  static PermissionDenial? denial(
    HomeOperation operation, {
    required UserRole? instanceRole,
    required HomeSupport support,
    HomeRole? homeRole,
  }) {
    if (instanceRole == null || !operation.endpoint.allows(instanceRole)) {
      return PermissionDenial.instanceRole;
    }
    // An older GI Core has no homes: the catalog roles are everything.
    if (support == HomeSupport.unsupported) return null;
    if (support == HomeSupport.unknown || homeRole == null) {
      return operation.isWrite ? PermissionDenial.unconfirmed : null;
    }
    return permissionsOf(homeRole).contains(operation.permission)
        ? null
        : PermissionDenial.homeRole;
  }
}
