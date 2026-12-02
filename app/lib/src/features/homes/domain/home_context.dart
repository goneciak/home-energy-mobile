import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/homes/domain/permission_resolver.dart';

part 'home_context.freezed.dart';

/// The homes of the signed-in user on the connected GI Core.
@freezed
sealed class HomeContext with _$HomeContext {
  const new _();

  /// An older GI Core without homes. No `homeId` is ever sent.
  const factory unsupported() = HomesUnsupported;

  /// Not answered yet.
  const factory loading() = HomesLoading;

  /// GI Core has homes and the user has access to none.
  const factory noHome() = HomesNone;

  /// Several homes and no (still existing) remembered choice.
  const factory needsSelection(List<HomeSummary> homes) = HomesNeedSelection;

  /// [home] is the selected one of [homes].
  const factory active(HomeSummary home, List<HomeSummary> homes) = HomesActive;

  /// The homes could not be read. [rememberedHomeId] is kept; [cachedHomes]
  /// are for display only and grant nothing. [knownSupport] is `supported`
  /// only when an earlier answer proved it.
  const factory unavailable({
    required HomeSupport knownSupport,
    String? rememberedHomeId,
    @Default(<HomeSummary>[]) List<HomeSummary> cachedHomes,
    ApiFailure? failure,
  }) = HomesUnavailable;

  HomeSupport get support => switch (this) {
    HomesUnsupported() => HomeSupport.unsupported,
    HomesLoading() => HomeSupport.unknown,
    HomesNone() ||
    HomesNeedSelection() ||
    HomesActive() => HomeSupport.supported,
    HomesUnavailable(:final knownSupport) => knownSupport,
  };

  /// The selected home, when there is one.
  HomeSummary? get activeHome => switch (this) {
    HomesActive(:final home) => home,
    _ => null,
  };

  /// The role in the home a resource belongs to: [homeId], else the active
  /// home. `null` when not known, [HomeRole.unknown] without a relation.
  HomeRole? roleFor(String? homeId) => switch (this) {
    HomesActive(:final home, :final homes) =>
      homeId == null ? home.role : _roleIn(homes, homeId),
    HomesNeedSelection(:final homes) =>
      homeId == null ? null : _roleIn(homes, homeId),
    HomesNone() => HomeRole.unknown,
    HomesUnsupported() || HomesLoading() || HomesUnavailable() => null,
  };

  static HomeRole _roleIn(List<HomeSummary> homes, String homeId) {
    for (final home in homes) {
      if (home.id == homeId) return home.role;
    }
    return HomeRole.unknown;
  }
}

/// The instance role and the homes of the signed-in user, ready to be asked.
@freezed
abstract class AccessContext with _$AccessContext {
  const factory({required UserRole? instanceRole, required HomeContext homes}) =
      _AccessContext;
  const new _();

  /// Why [operation] on a resource of home [homeId] (`null`: the active
  /// home) is not offered; `null` when it is.
  PermissionDenial? denial(HomeOperation operation, {String? homeId}) =>
      PermissionResolver.denial(
        operation,
        instanceRole: instanceRole,
        support: homes.support,
        homeRole: homes.roleFor(homeId),
      );

  bool allows(HomeOperation operation, {String? homeId}) =>
      denial(operation, homeId: homeId) == null;

  /// Whether a refusal is explained to the user. Without homes the app keeps
  /// showing what it always has.
  bool get explainsDenials => homes.support != HomeSupport.unsupported;
}
