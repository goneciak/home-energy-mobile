import 'package:gi_core_api/src/failures/api_failure.dart';
import 'package:gi_core_api/src/models/home.dart';
import 'package:meta/meta.dart';

/// Whether the GI Core instance separates its data into homes.
enum HomeSupport {
  /// `GET /homes` answered: `homeId` may be sent where the catalog declares
  /// it.
  supported,

  /// `GET /homes` is `HTTP_404`: an older GI Core. `homeId` must never be
  /// sent; it rejects unknown fields.
  unsupported,

  /// Not asked yet, or the request failed for another reason. `homeId` must
  /// not be sent.
  unknown,
}

/// Classifies how `GET /homes` ended: `null` [error] is a 200 (an empty list
/// included). Only `HTTP_404` ([RouteAbsentFailure]) proves that homes do not
/// exist.
HomeSupport classifyHomeSupport(Object? error) => switch (error) {
  null => HomeSupport.supported,
  RouteAbsentFailure() => HomeSupport.unsupported,
  _ => HomeSupport.unknown,
};

/// The answer of `GiCoreClient.discoverHomes`.
@immutable
final class HomeDiscovery {
  const new(this.support, {this.homes = const [], this.failure});

  /// What this request proved.
  final HomeSupport support;

  /// The accessible homes; empty unless [support] is
  /// [HomeSupport.supported] (and possibly then too: a user without a home).
  final List<HomeSummary> homes;

  /// Why nothing was proven; set only with [HomeSupport.unknown].
  final ApiFailure? failure;

  @override
  String toString() =>
      'HomeDiscovery(${support.name}, ${homes.length} homes, '
      '${failure?.code})';
}

/// The server refused a call because of the user's access to a home
/// (`HOME_FORBIDDEN` or `HOME_NOT_FOUND`): the list of homes or the user's
/// role in one may have changed and should be read again.
@immutable
final class HomeAccessChange {
  const new({required this.code, required this.endpointId, this.homeId});

  /// The server error code.
  final String code;

  /// Catalog id of the refused call.
  final String endpointId;

  /// The `homeId` the refused call named, when it named one.
  final String? homeId;

  @override
  bool operator ==(Object other) =>
      other is HomeAccessChange &&
      other.code == code &&
      other.endpointId == endpointId &&
      other.homeId == homeId;

  @override
  int get hashCode => Object.hash(code, endpointId, homeId);

  @override
  String toString() => 'HomeAccessChange($code, $endpointId)';
}
