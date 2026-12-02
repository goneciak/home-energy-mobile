import 'package:gi_core_api/gi_core_api.dart';

/// What the members screen offers, from the members GI Core listed. It never
/// replaces GI Core, which refuses what a role may not do.
abstract final class MemberRules {
  /// The name to show for [member]: the full name, else the e-mail address.
  static String displayName(HomeMember member) =>
      member.fullName ?? member.email;

  /// Whether a user with [role] in a home may leave it. Only a real
  /// membership can be removed; temporary service access is not one.
  static bool mayLeave(HomeRole role) =>
      HomeMember.assignableRoles.contains(role);

  static int ownerCount(List<HomeMember> members) =>
      members.where((member) => member.role == HomeRole.owner).length;

  /// Whether [userId] is the only owner, so GI Core refuses to demote or
  /// remove them (`409 LAST_OWNER`).
  static bool isSoleOwner(List<HomeMember> members, String userId) =>
      ownerCount(members) <= 1 &&
      members.any(
        (member) => member.userId == userId && member.role == HomeRole.owner,
      );

  /// The roles an owner may give [member] instead of their own.
  static List<HomeRole> rolesToOffer(HomeMember member) => [
    for (final role in HomeMember.assignableRoles)
      if (role != member.role) role,
  ];
}
