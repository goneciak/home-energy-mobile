import 'package:freezed_annotation/freezed_annotation.dart';

part 'home.freezed.dart';
part 'home.g.dart';

/// The signed-in user's effective role in one home. It is separate from the
/// instance role (`UserRole`): an instance administrator may have no access
/// to a home, and an instance `USER` may own one.
@JsonEnum(fieldRename: FieldRename.screamingSnake)
enum HomeRole {
  owner,
  member,
  viewer,

  /// Temporary service access to the home.
  service,
  unknown,
}

/// The longest home name GI Core accepts.
const homeNameMaxLength = 80;

/// Whether [name], without surrounding spaces, may be the name of a home.
bool isValidHomeName(String name) {
  final length = name.trim().runes.length;
  return length > 0 && length <= homeNameMaxLength;
}

/// Element of `GET /homes` (a plain array, sorted by name): a home the
/// signed-in user can access. Only GI Core versions with homes have the
/// route.
@freezed
abstract class HomeSummary with _$HomeSummary {
  const factory({
    required String id,
    required String name,
    @JsonKey(unknownEnumValue: HomeRole.unknown)
    @Default(HomeRole.unknown)
    HomeRole role,
  }) = _HomeSummary;

  factory fromJson(Map<String, dynamic> json) => _$HomeSummaryFromJson(json);
}
