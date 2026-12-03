import 'package:gi_core_api/gi_core_api.dart';

/// The pairing endpoints the app uses. Throws only [ApiFailure].
abstract interface class PairingSource {
  Future<DevicePairing> claim({
    required String code,
    required String name,
    required String homeId,
    String? roomId,
  });

  Future<DevicePairing> status(String pairingId, {CancelToken? cancelToken});

  Future<DevicePairing> cancel(String pairingId);

  Future<DeviceUnpairResult> unpair(String deviceId);
}

/// [PairingSource] backed by the GI Core client.
final class GiCorePairingSource implements PairingSource {
  const new(this._client);

  final GiCoreClient _client;

  @override
  Future<DevicePairing> claim({
    required String code,
    required String name,
    required String homeId,
    String? roomId,
  }) => _client.claimPairing(
    code: code,
    name: name,
    homeId: homeId,
    roomId: roomId,
  );

  @override
  Future<DevicePairing> status(String pairingId, {CancelToken? cancelToken}) =>
      _client.pairingStatus(pairingId, cancelToken: cancelToken);

  @override
  Future<DevicePairing> cancel(String pairingId) =>
      _client.cancelPairing(pairingId);

  @override
  Future<DeviceUnpairResult> unpair(String deviceId) =>
      _client.unpairDevice(deviceId);
}
