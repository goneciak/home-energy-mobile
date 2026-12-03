import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/homes/application/command_guard.dart';
import 'package:meta/meta.dart';

/// Why a code was not accepted, or why it is not known whether it was.
enum PairingProblem {
  codeInvalid,
  tooManyAttempts,
  notLinked,
  cloudUnreachable,
  pairedElsewhere,
  unsupportedType,
  roomInvalid,
  nameInvalid,
  forbidden,

  /// This GI Core has no pairing at all (`HTTP_404`).
  coreTooOld,

  /// The request never reached GI Home.
  unreachable,

  /// No answer: GI Core may hold the pairing. The same code sent again
  /// answers that pairing.
  outcomeUnknown,

  /// The code is already being paired with another home of the user.
  otherHome,
  generic,
}

/// How a pairing ended without a device.
enum PairingEnd {
  expired,
  refusedOnDevice,
  cancelled,

  /// GI Core no longer knows the pairing, or the user lost access to it.
  gone,
  forbidden,
  coreTooOld,
  generic,
}

/// What a failed claim means.
PairingProblem claimProblemOf(ApiFailure failure) => switch (failure) {
  RouteAbsentFailure() => PairingProblem.coreTooOld,
  RateLimitedFailure() => PairingProblem.tooManyAttempts,
  UnreachableFailure() ||
  LocalNetworkDeniedFailure() => PairingProblem.unreachable,
  _ => switch (failure.code) {
    GiErrorCodes.pairingCodeInvalid => PairingProblem.codeInvalid,
    GiErrorCodes.pairingTooManyAttempts => PairingProblem.tooManyAttempts,
    GiErrorCodes.pairingApplianceNotLinked => PairingProblem.notLinked,
    GiErrorCodes.pairingCloudUnreachable => PairingProblem.cloudUnreachable,
    GiErrorCodes.pairingDeviceAlreadyRegistered =>
      PairingProblem.pairedElsewhere,
    GiErrorCodes.pairingDeviceTypeUnsupported => PairingProblem.unsupportedType,
    GiErrorCodes.pairingRoomInvalid => PairingProblem.roomInvalid,
    GiErrorCodes.pairingNameInvalid => PairingProblem.nameInvalid,
    GiErrorCodes.pairingFailed => PairingProblem.generic,
    GiErrorCodes.forbidden ||
    GiErrorCodes.homeForbidden ||
    GiErrorCodes.homeNotFound => PairingProblem.forbidden,
    _ when leavesOutcomeUnknown(failure) => PairingProblem.outcomeUnknown,
    _ => PairingProblem.generic,
  },
};

/// The end a failed status or cancel request proves, or `null` when the
/// pairing may well be open and is asked again.
PairingEnd? endProvenBy(ApiFailure failure) => switch (failure) {
  RouteAbsentFailure() => PairingEnd.coreTooOld,
  ForbiddenFailure() => PairingEnd.forbidden,
  NotFoundFailure(code: GiErrorCodes.pairingNotFound) => PairingEnd.gone,
  _ => null,
};

/// Where "Add device" stands.
@immutable
sealed class PairingFlow {
  const new();
}

/// The form; [problem] is why the last code did not start a pairing.
final class PairingForm extends PairingFlow {
  const new({this.busy = false, this.problem});

  final bool busy;
  final PairingProblem? problem;
}

/// The device waits for its Confirm button, or GI Core is finishing.
final class PairingWaiting extends PairingFlow {
  const new(
    this.pairing, {
    this.pollFailure,
    this.cancelling = false,
    this.cancelFailed = false,
  });

  final DevicePairing pairing;

  /// Why the last status request failed.
  final ApiFailure? pollFailure;
  final bool cancelling;
  final bool cancelFailed;

  PairingWaiting copy({
    DevicePairing? pairing,
    ApiFailure? Function()? pollFailure,
    bool? cancelling,
    bool? cancelFailed,
  }) => PairingWaiting(
    pairing ?? this.pairing,
    pollFailure: pollFailure == null ? this.pollFailure : pollFailure(),
    cancelling: cancelling ?? this.cancelling,
    cancelFailed: cancelFailed ?? this.cancelFailed,
  );
}

/// The device is paired.
final class PairingDone extends PairingFlow {
  const new(this.deviceId);

  final String deviceId;
}

final class PairingEnded extends PairingFlow {
  const new(this.end);

  final PairingEnd end;
}

/// What [pairing], as GI Core answered it, means. A completed pairing without
/// a device is still waited for: there is nothing to open yet.
PairingFlow flowOf(DevicePairing pairing) => switch (pairing.state) {
  PairingState.completed when pairing.deviceId != null => PairingDone(
    pairing.deviceId!,
  ),
  PairingState.failed => PairingEnded(_endOf(pairing.failureCode)),
  PairingState.cancelled => PairingEnded(
    _endOf(pairing.failureCode ?? 'CANCELLED_BY_OWNER'),
  ),
  _ => PairingWaiting(pairing),
};

PairingEnd _endOf(String? code) => switch (code) {
  'EXPIRED' || 'SESSION_GONE' => PairingEnd.expired,
  'DEVICE_REFUSED' => PairingEnd.refusedOnDevice,
  'CANCELLED_BY_OWNER' => PairingEnd.cancelled,
  _ => PairingEnd.generic,
};
