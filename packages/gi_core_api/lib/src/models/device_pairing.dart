import 'package:freezed_annotation/freezed_annotation.dart';

part 'device_pairing.freezed.dart';
part 'device_pairing.g.dart';

/// The symbols of a pairing code (Crockford base32: no I, L, O, U).
const pairingCodeAlphabet = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

/// How many symbols a pairing code has, without the hyphen.
const pairingCodeLength = 8;

/// The longest name of a paired device GI Core accepts.
const pairingNameMaxLength = 80;

/// What was typed as a pairing code, as GI UI reads it: upper case, anything
/// but letters and digits dropped, the look-alikes O, I and L read as 0, 1
/// and 1, U dropped, at most [pairingCodeLength] symbols, shown as
/// `XXXX-XXXX`.
String normalizePairingCode(String raw) {
  final all = raw
      .toUpperCase()
      .replaceAll(RegExp('[^0-9A-Z]'), '')
      .replaceAll('O', '0')
      .replaceAll(RegExp('[IL]'), '1')
      .replaceAll('U', '');
  final code = all.length > pairingCodeLength
      ? all.substring(0, pairingCodeLength)
      : all;
  return code.length > 4
      ? '${code.substring(0, 4)}-${code.substring(4)}'
      : code;
}

/// Whether [code], as returned by [normalizePairingCode], is a whole code.
bool isPairingCodeComplete(String code) {
  final symbols = code.replaceAll('-', '');
  return symbols.length == pairingCodeLength &&
      symbols.split('').every(pairingCodeAlphabet.contains);
}

/// Whether [name], without surrounding spaces, may name a paired device.
bool isValidPairingName(String name) {
  final length = name.trim().length;
  return length > 0 && length <= pairingNameMaxLength;
}

/// Where a pairing stands.
@JsonEnum(fieldRename: FieldRename.screamingSnake)
enum PairingState {
  /// The device waits for its Confirm button to be held.
  awaitingConfirm,

  /// Confirmed on the device; GI Core is finishing.
  completing,
  completed,
  failed,
  cancelled,
  unknown;

  /// Whether nothing about the pairing can change any more.
  bool get isFinal => this == completed || this == failed || this == cancelled;
}

/// A pairing as `POST /device-pairing`, `GET /device-pairing/:id` and
/// `DELETE /device-pairing/:id` answer it. It never holds the code.
@freezed
abstract class DevicePairing with _$DevicePairing {
  const factory({
    required String pairingId,
    required String homeId,
    required String name,
    @JsonKey(unknownEnumValue: PairingState.unknown)
    @Default(PairingState.unknown)
    PairingState state,

    /// Set only once [state] is [PairingState.completed].
    String? deviceId,

    /// `EXPIRED`, `SESSION_GONE`, `DEVICE_REFUSED`, `CANCELLED_BY_OWNER`.
    String? failureCode,
    @Default('') String deviceType,
    @Default('') String deviceLabel,
  }) = _DevicePairing;

  factory fromJson(Map<String, dynamic> json) => _$DevicePairingFromJson(json);
}

/// `POST /device-pairing/devices/:deviceId/unpair`.
@freezed
abstract class DeviceUnpairResult with _$DeviceUnpairResult {
  const factory({
    required String deviceId,
    required bool unpaired,

    /// `false` when GI Cloud did not confirm revoking the device's identity.
    required bool cloudIdentityRevoked,
  }) = _DeviceUnpairResult;

  factory fromJson(Map<String, dynamic> json) =>
      _$DeviceUnpairResultFromJson(json);
}
