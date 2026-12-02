import 'package:gi_core_api/gi_core_api.dart';

/// The one endpoint of the device events screen. Throws only [ApiFailure]; it
/// only reads.
abstract interface class DeviceEventsReadSource {
  /// `GET /devices/:id/events?limit=`.
  Future<DeviceEvents> events(String deviceId, {required int limit});
}

/// [DeviceEventsReadSource] backed by the GI Core client.
final class GiCoreDeviceEventsReadSource implements DeviceEventsReadSource {
  const new(this._client, {this.cancelToken});

  /// Cancels the read when the home it was made for is left.
  final CancelToken? cancelToken;

  final GiCoreClient _client;

  @override
  Future<DeviceEvents> events(String deviceId, {required int limit}) =>
      _client.deviceEvents(deviceId, limit: limit, cancelToken: cancelToken);
}
