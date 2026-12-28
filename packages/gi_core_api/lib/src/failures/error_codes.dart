import 'package:gi_core_api/src/failures/api_failure.dart';

/// Server error codes the device-control screens handle (plan §8.2,
/// M2). They pass through [ApiFailure.code] unchanged; the status in each
/// comment decides the [ApiFailure] variant.
abstract final class GiErrorCodes {
  /// Client code, 401: the access token of a write was refused, the session
  /// has been refreshed and the write was not sent again.
  static const sessionRenewedActionNotRepeated =
      'SESSION_RENEWED_ACTION_NOT_REPEATED';

  /// 404: the entity is not (or no longer) part of this device.
  static const deviceEntityNotFound = 'DEVICE_ENTITY_NOT_FOUND';

  /// 404: the device does not exist, or (GI Core with homes) it belongs to a
  /// home the user cannot access.
  static const deviceNotFound = 'DEVICE_NOT_FOUND';

  /// 409: switching ON while heating is suspended (every switch of the
  /// device; switching OFF is always allowed).
  static const heatingSuspended = 'HEATING_SUSPENDED';

  /// 409: the entity is disabled.
  static const entityDisabled = 'ENTITY_DISABLED';

  /// 422: the entity is not a writable switch.
  static const entityNotWritable = 'ENTITY_NOT_WRITABLE';

  /// 503: the device's stored status is not ONLINE or the entity is
  /// unavailable. Nothing was sent.
  static const deviceOffline = 'DEVICE_OFFLINE';

  /// 503: a legacy ESPHome device without a known address. Nothing was sent.
  static const espHomeDeviceUnreachable = 'ESPHOME_DEVICE_UNREACHABLE';

  /// 502: the ESPHome device answered with a non-2xx status. Missing from
  /// the original plan §8.2; handled like [espHomeCommandUnconfirmed].
  static const espHomeCommandRejected = 'ESPHOME_COMMAND_REJECTED';

  /// 502: the device's echo was malformed or did not match the request.
  static const espHomeCommandUnconfirmed = 'ESPHOME_COMMAND_UNCONFIRMED';

  /// 504: transport error or abort while talking to the device; the
  /// command may or may not have been executed.
  static const espHomeCommandTimeout = 'ESPHOME_COMMAND_TIMEOUT';

  /// 400: the device host resolves to a non-private address.
  static const espHomeHostForbidden = 'ESPHOME_HOST_FORBIDDEN';

  /// 404: the automation rule does not exist (PATCH and DELETE
  /// `/automations/:id`). A GI Core with homes answers the same when the user
  /// may not do this in the rule's home.
  static const automationNotFound = 'AUTOMATION_NOT_FOUND';

  /// 404: the room does not exist (also `roomId` of `PATCH /devices/:id`).
  static const roomNotFound = 'ROOM_NOT_FOUND';

  /// 409: another room already has this name.
  static const roomNameExists = 'ROOM_NAME_EXISTS';

  /// 400: the room failed domain validation.
  static const roomInvalid = 'ROOM_INVALID';

  /// 400: the request body failed validation.
  static const validationFailed = 'VALIDATION_FAILED';

  /// 403: the user's role may not call the endpoint.
  static const forbidden = 'HTTP_403';

  /// 404: the heating schedule does not exist or belongs to another device
  /// (PATCH and DELETE `/devices/:deviceId/schedules/:scheduleId`).
  static const heatingScheduleNotFound = 'HEATING_SCHEDULE_NOT_FOUND';

  /// 404: no session with this id.
  static const authSessionNotFound = 'AUTH_SESSION_NOT_FOUND';

  /// 403: the session belongs to another user.
  static const authSessionForbidden = 'AUTH_SESSION_FORBIDDEN';

  /// 400: wrong e-mail or recovery code (deliberately indistinguishable).
  static const authRecoveryInvalid = 'AUTH_RECOVERY_INVALID';

  /// 400: the history range is invalid (an unparsable date or
  /// `from >= to`).
  static const historyRangeInvalid = 'HISTORY_RANGE_INVALID';

  /// 422: the call needs a `homeId` (the user has access to several homes,
  /// or to none).
  static const homeRequired = 'HOME_REQUIRED';

  /// 404: the home does not exist or the user has no access to it.
  static const homeNotFound = 'HOME_NOT_FOUND';

  /// 403: the user's role in the home does not allow this action.
  static const homeForbidden = 'HOME_FORBIDDEN';

  /// 429: throttled (recovery reset: 5 requests per 15 minutes).
  static const rateLimited = 'HTTP_429';

  /// 409: a home must keep at least one owner (`PUT .../members/:id/role`,
  /// `DELETE .../members/:id`).
  static const lastOwner = 'LAST_OWNER';

  /// 404: the invitation is invalid, expired or addressed to another account.
  static const inviteInvalid = 'INVITE_INVALID';

  /// 404: the pairing code is wrong, expired or already used.
  static const pairingCodeInvalid = 'PAIRING_CODE_INVALID';

  /// 429: too many wrong codes.
  static const pairingTooManyAttempts = 'PAIRING_TOO_MANY_ATTEMPTS';

  /// 409: this GI Home is not linked to GI Cloud.
  static const pairingApplianceNotLinked = 'PAIRING_APPLIANCE_NOT_LINKED';

  /// 502: GI Cloud cannot be reached from this GI Home.
  static const pairingCloudUnreachable = 'PAIRING_CLOUD_UNREACHABLE';

  /// 502: GI Cloud refused for another reason.
  static const pairingFailed = 'PAIRING_FAILED';

  /// 409: the device is paired with another home.
  static const pairingDeviceAlreadyRegistered =
      'PAIRING_DEVICE_ALREADY_REGISTERED';

  /// 422: this GI Core does not pair this type of device.
  static const pairingDeviceTypeUnsupported = 'PAIRING_DEVICE_TYPE_UNSUPPORTED';

  /// 422: the room is not part of the home.
  static const pairingRoomInvalid = 'PAIRING_ROOM_INVALID';

  /// 422: the device name is not accepted.
  static const pairingNameInvalid = 'PAIRING_NAME_INVALID';

  /// 404: no such pairing, or no access to its home.
  static const pairingNotFound = 'PAIRING_NOT_FOUND';

  /// 400: unknown category or missing `scopeId` for HOME/DEVICE override.
  static const notificationOverrideInvalid = 'NOTIFICATION_OVERRIDE_INVALID';

  /// 404: the notification does not exist or belongs to another user.
  static const notificationNotFound = 'NOTIFICATION_NOT_FOUND';

  /// 404: the push installation does not exist.
  static const pushInstallationNotFound = 'PUSH_INSTALLATION_NOT_FOUND';

  /// 429: test push sent too frequently (1 per 10 s per phone).
  static const pushTestTooFrequent = 'PUSH_TEST_TOO_FREQUENT';
}

/// Home-access classification of an [ApiFailure].
extension HomeFailure on ApiFailure {
  /// The user's access to a home is not what the app assumed
  /// (`HOME_FORBIDDEN`, `HOME_NOT_FOUND`): read the homes again. The refused
  /// call is not repeated.
  bool get isHomeAccessFailure => switch (this) {
    ForbiddenFailure(code: GiErrorCodes.homeForbidden) ||
    NotFoundFailure(code: GiErrorCodes.homeNotFound) => true,
    _ => false,
  };

  /// The server needs to be told which home is meant (422 `HOME_REQUIRED`).
  bool get isHomeRequired => code == GiErrorCodes.homeRequired;
}

/// Device-command classification of an [ApiFailure].
extension DeviceCommandFailure on ApiFailure {
  /// The command reached the device path but its result is unknown: the
  /// device rejected it, its echo did not match, or it timed out (502
  /// `ESPHOME_COMMAND_REJECTED`/`_UNCONFIRMED`, 504 `_TIMEOUT`), or no answer
  /// arrived at all ([TimeoutFailure]). The switch state must be re-read
  /// before anything is retried.
  bool get isCommandOutcomeUnknown => switch (this) {
    TimeoutFailure() => true,
    ServerFailure(
      errorCode: GiErrorCodes.espHomeCommandRejected ||
          GiErrorCodes.espHomeCommandUnconfirmed ||
          GiErrorCodes.espHomeCommandTimeout,
    ) =>
      true,
    _ => false,
  };
}
