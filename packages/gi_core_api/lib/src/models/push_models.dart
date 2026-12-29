import 'package:freezed_annotation/freezed_annotation.dart';

part 'push_models.freezed.dart';
part 'push_models.g.dart';

/// Platform of a push registration (`RegisterPushDto.platform`).
@JsonEnum(alwaysCreate: true)
enum PushPlatform {
  @JsonValue('IOS')
  ios,
  @JsonValue('ANDROID')
  android,
  unknown;

  String get wireValue => switch (this) {
    ios => 'IOS',
    android => 'ANDROID',
    unknown => 'UNKNOWN',
  };
}

/// Push delivery provider (`RegisterPushDto.provider`).
@JsonEnum(alwaysCreate: true)
enum PushProvider {
  @JsonValue('FCM')
  fcm,
  @JsonValue('APNS')
  apns,
  @JsonValue('TEST')
  test,
  unknown;

  String get wireValue => switch (this) {
    fcm => 'FCM',
    apns => 'APNS',
    test => 'TEST',
    unknown => 'UNKNOWN',
  };
}

/// Request body of `POST /api/v1/push/installations`.
@freezed
abstract class RegisterPushRequest with _$RegisterPushRequest {
  const factory({
    required String appInstallId,
    required PushPlatform platform,
    required PushProvider provider,
    required String token,
    @JsonKey(includeIfNull: false) String? appVersion,
    @JsonKey(includeIfNull: false) String? locale,
  }) = _RegisterPushRequest;

  factory fromJson(Map<String, dynamic> json) =>
      _$RegisterPushRequestFromJson(json);
}

/// One registered phone installation returned by `/api/v1/push/installations`.
@freezed
abstract class PushInstallation with _$PushInstallation {
  const factory({
    required String id,
    required String appInstallId,
    @JsonKey(unknownEnumValue: PushPlatform.unknown)
    required PushPlatform platform,
    @JsonKey(unknownEnumValue: PushProvider.unknown)
    required PushProvider provider,
    required DateTime lastSeenAt,
    required bool invalidated,
    String? appVersion,
  }) = _PushInstallation;

  factory fromJson(Map<String, dynamic> json) =>
      _$PushInstallationFromJson(json);
}

/// Classification of `PushTestResult.kind`.
enum PushTestFailureKind {
  invalidToken,
  retryable,
  other;

  static PushTestFailureKind? fromWire(String? kind) => switch (kind) {
    null => null,
    'INVALID_TOKEN' => invalidToken,
    'RETRYABLE' => retryable,
    _ => other,
  };
}

/// Response of `POST /api/v1/push/installations/:appInstallId/test`.
@freezed
abstract class PushTestResult with _$PushTestResult {
  const factory({
    required bool accepted,
    String? providerMessageId,
    String? error,
    String? kind,
    String? hint,
  }) = _PushTestResult;
  const new _();

  factory fromJson(Map<String, dynamic> json) => _$PushTestResultFromJson(json);

  PushTestFailureKind? get failureKind => PushTestFailureKind.fromWire(kind);

  bool get needsTokenRefresh =>
      !accepted &&
      (failureKind == PushTestFailureKind.invalidToken ||
          error == 'TOKEN_INVALIDATED');
}
