import 'package:gi_core_api/gi_core_api.dart';

/// The home endpoints the member screens use. Throws only [ApiFailure].
abstract interface class HomeManagementSource {
  /// `GET /homes/:homeId/members` (owners of the home only).
  Future<List<HomeMember>> members(String homeId);

  /// `POST /homes/invitations/accept`. The token is passed through and kept
  /// nowhere.
  Future<AcceptedInvitation> acceptInvitation(String token);

  /// `PUT /homes/:homeId/members/:userId/role`.
  Future<void> changeRole(String homeId, String userId, HomeRole role);

  /// `DELETE /homes/:homeId/members/:userId`.
  Future<void> removeMember(String homeId, String userId);

  /// `PATCH /homes/:homeId`.
  Future<void> rename(String homeId, String name);

  /// `PUT /homes/devices/:deviceId/home`.
  Future<void> moveDevice(String deviceId, String targetHomeId);
}

/// [HomeManagementSource] backed by the GI Core client.
final class GiCoreHomeManagementSource implements HomeManagementSource {
  const new(this._client, {this.cancelToken});

  /// Cancels the read when the home it was made for is left. Writes are
  /// never cancelled.
  final CancelToken? cancelToken;

  final GiCoreClient _client;

  @override
  Future<List<HomeMember>> members(String homeId) =>
      _client.homeMembers(homeId, cancelToken: cancelToken);

  @override
  Future<AcceptedInvitation> acceptInvitation(String token) =>
      _client.acceptInvitation(token);

  @override
  Future<void> changeRole(String homeId, String userId, HomeRole role) =>
      _client.changeMemberRole(homeId, userId, role);

  @override
  Future<void> removeMember(String homeId, String userId) =>
      _client.removeMember(homeId, userId);

  @override
  Future<void> rename(String homeId, String name) =>
      _client.renameHome(homeId, name);

  @override
  Future<void> moveDevice(String deviceId, String targetHomeId) =>
      _client.moveDeviceToHome(deviceId, targetHomeId);
}
