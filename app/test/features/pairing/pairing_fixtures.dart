import 'dart:async';

import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/pairing/data/pairing_source.dart';

DevicePairing pairing(
  PairingState state, {
  String? deviceId,
  String? failureCode,
  String homeId = 'home-1',
  String id = 'pairing-1',
}) => DevicePairing(
  pairingId: id,
  homeId: homeId,
  name: 'Kocioł',
  deviceType: 'gi.boiler',
  deviceLabel: 'GI Boiler',
  state: state,
  deviceId: deviceId,
  failureCode: failureCode,
);

/// A [PairingSource] that answers what a test says and counts the requests.
final class FakePairingSource implements PairingSource {
  int claims = 0;
  int statuses = 0;
  int cancels = 0;
  int unpairs = 0;

  Future<DevicePairing> Function() onClaim = () async =>
      pairing(PairingState.awaitingConfirm);
  Future<DevicePairing> Function() onStatus = () async =>
      pairing(PairingState.awaitingConfirm);
  Future<DevicePairing> Function() onCancel = () async =>
      pairing(PairingState.cancelled, failureCode: 'CANCELLED_BY_OWNER');
  Future<DeviceUnpairResult> Function() onUnpair = () async =>
      const DeviceUnpairResult(
        deviceId: 'dev-1',
        unpaired: true,
        cloudIdentityRevoked: true,
      );

  @override
  Future<DevicePairing> claim({
    required String code,
    required String name,
    required String homeId,
    String? roomId,
  }) {
    claims++;
    return onClaim();
  }

  @override
  Future<DevicePairing> status(String pairingId, {CancelToken? cancelToken}) {
    statuses++;
    return onStatus();
  }

  @override
  Future<DevicePairing> cancel(String pairingId) {
    cancels++;
    return onCancel();
  }

  @override
  Future<DeviceUnpairResult> unpair(String deviceId) {
    unpairs++;
    return onUnpair();
  }
}
