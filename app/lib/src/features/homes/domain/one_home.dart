import 'package:gi_core_api/gi_core_api.dart';

/// [items] as the answer to a list read made with [homeId].
///
/// A list asked without a `homeId` is the union of the user's homes on a GI
/// Core that has them. That happens while the app still takes it for an older
/// one (remembered from before an upgrade, or the homes could not be read).
/// Homes are never shown together, so such a list is refused: throws
/// [ApiFailure].
List<T> ofOneHome<T>(
  List<T> items, {
  required String? homeId,
  required String? Function(T item) homeOf,
}) {
  if (homeId == null && items.map(homeOf).nonNulls.toSet().length > 1) {
    throw const ApiFailure.unexpectedResponse(statusCode: 200);
  }
  return items;
}
