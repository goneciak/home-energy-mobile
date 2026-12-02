import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/devices/domain/heating_permission.dart';
import 'package:gi_home/src/features/homes/application/home_context_notifier.dart';
import 'package:gi_home/src/features/homes/domain/home_context.dart';

/// The homes of a screen or provider under test, without asking a GI Core.
Override homesOverride([HomeContext homes = const HomeContext.unsupported()]) =>
    homeContextProvider.overrideWithBuild((ref, notifier) => homes);

/// What [role] may do with heating on [homes] (by default a GI Core without
/// homes), for a device of home [homeId].
HeatingPermission heatingPermission(
  UserRole? role, {
  HomeContext homes = const HomeContext.unsupported(),
  String? homeId,
}) => HeatingPermission.resolve(
  AccessContext(instanceRole: role, homes: homes),
  homeId: homeId,
);

/// Homes that a test changes in the middle of a session.
class TestHomes extends Notifier<HomeContext> {
  new(this._initial);

  final HomeContext _initial;

  @override
  HomeContext build() => _initial;

  // A method reads better than a setter at the call sites.
  // ignore: use_setters_to_change_properties
  void change(HomeContext homes) => state = homes;
}

NotifierProvider<TestHomes, HomeContext> testHomesProvider(
  HomeContext initial,
) => NotifierProvider(() => TestHomes(initial));

/// [homesOverride] following [homes].
Override followingHomes(NotifierProvider<TestHomes, HomeContext> homes) =>
    homeContextProvider.overrideWithBuild((ref, notifier) => ref.watch(homes));

const testHomeId = 'home-1';
const otherHomeId = 'home-2';

/// A GI Core with homes whose active home gives the user [role].
HomeContext activeHome(HomeRole role, {String id = testHomeId}) {
  final home = HomeSummary(id: id, name: 'Dom', role: role);
  return HomeContext.active(home, [home]);
}

/// One account on one kind of GI Core, and what it may do there.
typedef AccessScenario = ({
  String name,
  UserRole role,
  HomeContext homes,
  bool read,
  bool control,
  bool manage,
});

/// The cases every permission gate is tested with.
final List<AccessScenario> accessScenarios = [
  (
    name: 'older Core, OWNER',
    role: UserRole.owner,
    homes: const HomeContext.unsupported(),
    read: true,
    control: true,
    manage: true,
  ),
  (
    name: 'older Core, USER',
    role: UserRole.user,
    homes: const HomeContext.unsupported(),
    read: false,
    control: false,
    manage: false,
  ),
  (
    name: 'ADMIN who is home OWNER',
    role: UserRole.admin,
    homes: activeHome(HomeRole.owner),
    read: true,
    control: true,
    manage: true,
  ),
  (
    name: 'ADMIN who is home MEMBER',
    role: UserRole.admin,
    homes: activeHome(HomeRole.member),
    read: true,
    control: true,
    manage: false,
  ),
  (
    name: 'ADMIN who is home VIEWER',
    role: UserRole.admin,
    homes: activeHome(HomeRole.viewer),
    read: true,
    control: false,
    manage: false,
  ),
  (
    name: 'ADMIN with a SERVICE grant',
    role: UserRole.admin,
    homes: activeHome(HomeRole.service),
    read: true,
    control: false,
    manage: false,
  ),
  (
    name: 'USER who is home OWNER',
    role: UserRole.user,
    homes: activeHome(HomeRole.owner),
    read: false,
    control: false,
    manage: false,
  ),
  (
    name: 'ADMIN without a home',
    role: UserRole.admin,
    homes: const HomeContext.noHome(),
    read: false,
    control: false,
    manage: false,
  ),
  (
    name: 'OWNER before the homes are known',
    role: UserRole.owner,
    homes: const HomeContext.loading(),
    read: true,
    control: false,
    manage: false,
  ),
];
