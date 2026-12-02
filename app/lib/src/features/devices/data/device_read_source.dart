import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/homes/domain/one_home.dart';

/// The read-only device endpoints the repositories depend on. Every method
/// throws only [ApiFailure].
abstract interface class DeviceReadSource {
  /// `GET /devices?limit=100`.
  Future<List<DeviceListItem>> devices();

  /// `GET /devices/:id`.
  Future<DeviceDetail> device(String id);

  /// `GET /rooms`.
  Future<List<Room>> rooms();
}

/// [DeviceReadSource] backed by the GI Core client.
final class GiCoreDeviceReadSource implements DeviceReadSource {
  const new(this._client, {this.homeId, this.cancelToken});

  /// The home the lists are narrowed to; `null` on a GI Core without homes.
  final String? homeId;

  /// Cancels the reads when the home they were made for is left.
  final CancelToken? cancelToken;

  /// The server caps `limit` at 100; one page covers a home (plan §4.1).
  static const pageSize = 100;

  final GiCoreClient _client;

  @override
  Future<List<DeviceListItem>> devices() async {
    final page = await _client.devices(
      homeId: homeId,
      cancelToken: cancelToken,
    );
    return ofOneHome(
      page.items,
      homeId: homeId,
      homeOf: (device) => device.homeId,
    );
  }

  @override
  Future<DeviceDetail> device(String id) =>
      _client.device(id, cancelToken: cancelToken);

  @override
  Future<List<Room>> rooms() async => ofOneHome(
    await _client.rooms(homeId: homeId, cancelToken: cancelToken),
    homeId: homeId,
    homeOf: (room) => room.homeId,
  );
}
