import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/homes/domain/permission_resolver.dart';

/// The rules written out independently of the implementation.
const Set<HomeOperation> _reads = {
  HomeOperation.readDevices,
  HomeOperation.readHistory,
  HomeOperation.readBoiler,
  HomeOperation.readEvents,
  HomeOperation.readSchedules,
  HomeOperation.readWeather,
};
const Set<HomeOperation> _control = {
  HomeOperation.switchEntity,
  HomeOperation.createSchedule,
  HomeOperation.updateSchedule,
  HomeOperation.deleteSchedule,
};
const Set<HomeOperation> _manage = {
  HomeOperation.suspendHeating,
  HomeOperation.editStrategy,
  HomeOperation.moveDevice,
  HomeOperation.createRoom,
  HomeOperation.editRoom,
  HomeOperation.setAutomationEnabled,
  HomeOperation.deleteAutomation,
  HomeOperation.pairDevice,
  HomeOperation.unpairDevice,
};

/// Operations of the members of a home: any instance role, but only an owner
/// of the home (leaving is the exception, see [_leave]).
const Set<HomeOperation> _members = {
  HomeOperation.readMembers,
  HomeOperation.changeMemberRole,
  HomeOperation.removeMember,
  HomeOperation.renameHome,
  HomeOperation.transferDevice,
};
const Set<HomeOperation> _membersWrite = {
  HomeOperation.renameHome,
  HomeOperation.transferDevice,
  HomeOperation.changeMemberRole,
  HomeOperation.removeMember,
};
const HomeOperation _leave = HomeOperation.leaveHome;

/// Asking GI Core for new weather: not a USER, any role in the home.
const HomeOperation _refresh = HomeOperation.refreshWeather;

bool _instanceAllows(HomeOperation operation, UserRole? role) {
  final admin = role == UserRole.owner || role == UserRole.admin;
  if (operation == _refresh) return admin || role == UserRole.service;
  if (_reads.contains(operation) ||
      _members.contains(operation) ||
      operation == _leave) {
    return admin || role == UserRole.user || role == UserRole.service;
  }
  return admin;
}

bool _homeAllows(HomeOperation operation, HomeRole role) {
  final read =
      _reads.contains(operation) || operation == HomeOperation.readAutomations;
  if (_members.contains(operation)) return role == HomeRole.owner;
  if (operation == _leave || operation == _refresh) {
    return role != HomeRole.unknown;
  }
  return switch (role) {
    HomeRole.owner => true,
    HomeRole.member => read || _control.contains(operation),
    HomeRole.viewer || HomeRole.service => read,
    HomeRole.unknown => false,
  };
}

PermissionDenial? _expected(
  HomeOperation operation,
  UserRole? role,
  HomeSupport support,
  HomeRole? homeRole,
) {
  if (!_instanceAllows(operation, role)) return PermissionDenial.instanceRole;
  if (support == HomeSupport.unsupported) return null;
  final write =
      _control.contains(operation) ||
      _manage.contains(operation) ||
      _membersWrite.contains(operation) ||
      operation == _leave ||
      operation == _refresh;
  if (support == HomeSupport.unknown || homeRole == null) {
    return write ? PermissionDenial.unconfirmed : null;
  }
  return _homeAllows(operation, homeRole) ? null : PermissionDenial.homeRole;
}

void main() {
  test('every operation is classified', () {
    expect({
      ..._reads,
      ..._control,
      ..._manage,
      ..._members,
      _leave,
      _refresh,
      HomeOperation.readAutomations,
    }, HomeOperation.values.toSet());
    for (final operation in HomeOperation.values) {
      expect(
        operation.isWrite,
        _control.contains(operation) ||
            _manage.contains(operation) ||
            _membersWrite.contains(operation) ||
            operation == _leave ||
            operation == _refresh,
        reason: operation.name,
      );
    }
  });

  test('the home matrix', () {
    expect(PermissionResolver.permissionsOf(HomeRole.owner), {
      HomePermission.read,
      HomePermission.diagnostics,
      HomePermission.control,
      HomePermission.manageDevices,
      HomePermission.manageMembers,
      HomePermission.adminHome,
    });
    expect(PermissionResolver.permissionsOf(HomeRole.member), {
      HomePermission.read,
      HomePermission.diagnostics,
      HomePermission.control,
    });
    expect(PermissionResolver.permissionsOf(HomeRole.viewer), {
      HomePermission.read,
    });
    expect(PermissionResolver.permissionsOf(HomeRole.service), {
      HomePermission.read,
      HomePermission.diagnostics,
    });
    expect(PermissionResolver.permissionsOf(HomeRole.unknown), isEmpty);
  });

  for (final operation in HomeOperation.values) {
    test('${operation.name}: instance roles x home roles x support', () {
      for (final role in <UserRole?>[null, ...UserRole.values]) {
        for (final support in HomeSupport.values) {
          for (final homeRole in <HomeRole?>[null, ...HomeRole.values]) {
            expect(
              PermissionResolver.denial(
                operation,
                instanceRole: role,
                support: support,
                homeRole: homeRole,
              ),
              _expected(operation, role, support, homeRole),
              reason: '$role, ${support.name}, $homeRole',
            );
          }
        }
      }
    });

    test('${operation.name}: an older GI Core follows the catalog', () {
      for (final role in UserRole.values) {
        final denial = PermissionResolver.denial(
          operation,
          instanceRole: role,
          support: HomeSupport.unsupported,
        );
        expect(
          denial == null,
          operation.endpoint.allows(role),
          reason: '$role',
        );
      }
    });
  }
}
