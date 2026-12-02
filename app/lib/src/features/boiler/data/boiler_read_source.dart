import 'package:gi_core_api/gi_core_api.dart';

/// The one GI Boiler endpoint the app reads. Throws only [ApiFailure]. There
/// is deliberately no write method: the GI Boiler screen is read only.
abstract interface class BoilerReadSource {
  /// `GET /devices/:id/boiler/config`.
  Future<BoilerConfig> config(String deviceId);
}

/// [BoilerReadSource] backed by the GI Core client.
final class GiCoreBoilerReadSource implements BoilerReadSource {
  const new(this._client, {this.cancelToken});

  /// Cancels the read when the home it was made for is left.
  final CancelToken? cancelToken;

  final GiCoreClient _client;

  @override
  Future<BoilerConfig> config(String deviceId) =>
      _client.boilerConfig(deviceId, cancelToken: cancelToken);
}
