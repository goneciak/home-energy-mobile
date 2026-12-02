import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gi_core_api/src/models/home.dart';

part 'home_members.freezed.dart';
part 'home_members.g.dart';

/// Element of `GET /homes/:homeId/members` (owners of the home only). It
/// carries personal data: show it, never log or cache it outside the
/// signed-in user's scope.
@freezed
abstract class HomeMember with _$HomeMember {
  const factory({
    required String userId,
    required String email,
    @JsonKey(unknownEnumValue: HomeRole.unknown)
    @Default(HomeRole.unknown)
    HomeRole role,
    String? firstName,
    String? lastName,
  }) = _HomeMember;

  const new _();

  factory fromJson(Map<String, dynamic> json) => _$HomeMemberFromJson(json);

  /// First and last name, or `null` when neither is set.
  String? get fullName {
    final parts = [
      for (final part in [firstName, lastName])
        if (part != null && part.trim().isNotEmpty) part.trim(),
    ];
    return parts.isEmpty ? null : parts.join(' ');
  }

  /// The roles an owner may give: `PUT .../role` accepts these three.
  static const List<HomeRole> assignableRoles = [
    HomeRole.owner,
    HomeRole.member,
    HomeRole.viewer,
  ];

  /// The request value of [role]; only [assignableRoles] have one.
  static String roleWireName(HomeRole role) {
    if (!assignableRoles.contains(role)) {
      throw ArgumentError.value(role, 'role', 'not assignable');
    }
    return role.name.toUpperCase();
  }
}

/// Answer of `POST /homes/invitations/accept`: the home joined and the role
/// there (an existing membership is never downgraded).
@freezed
abstract class AcceptedInvitation with _$AcceptedInvitation {
  const factory({
    required String homeId,
    @JsonKey(unknownEnumValue: HomeRole.unknown)
    @Default(HomeRole.unknown)
    HomeRole role,
  }) = _AcceptedInvitation;

  factory fromJson(Map<String, dynamic> json) =>
      _$AcceptedInvitationFromJson(json);
}
