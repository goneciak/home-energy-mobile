import 'package:freezed_annotation/freezed_annotation.dart';

part 'refresh_credential.freezed.dart';
part 'refresh_credential.g.dart';

/// How GI Core handed out a refresh token.
enum RefreshTransport {
  /// As the httpOnly `Set-Cookie` of an older GI Core.
  cookie,

  /// In the response body (mobile session mode).
  body,
}

/// The refresh token as persisted by the app (plan §7.1, ADR 0020). It is
/// never sent anywhere but `POST /auth/refresh`, and [toString] never prints
/// [value].
///
/// A record without `transport`, written before mobile session mode, is a
/// cookie.
@freezed
abstract class RefreshCredential with _$RefreshCredential {
  const factory({
    required String value,
    required DateTime obtainedAt,
    @JsonKey(unknownEnumValue: RefreshTransport.cookie)
    @Default(RefreshTransport.cookie)
    RefreshTransport transport,

    /// Name of the cookie the token is also sent as.
    @Default('gi_refresh_token') String name,
    @Default('/api/v1/auth/refresh') String path,

    /// Wall-clock end of the session, which counts from login and is not
    /// extended by a rotation; `null` when the server did not say.
    DateTime? absoluteExpiry,

    /// Incremented on every rotation; helps diagnose write-ahead issues.
    @Default(0) int generation,
  }) = _RefreshCredential;

  const new _();

  factory fromJson(Map<String, dynamic> json) =>
      _$RefreshCredentialFromJson(json);

  static const defaultName = 'gi_refresh_token';
  static const defaultPath = '/api/v1/auth/refresh';

  /// Longest token GI Core accepts in a request body.
  static const maxValueLength = 512;

  static final _bodyValue = RegExp(r'^[A-Za-z0-9._~-]+$');

  /// Whether [value] from a response body can be stored and sent back, also
  /// inside a `Cookie` header.
  static bool isUsableBodyValue(String value) =>
      value.length <= maxValueLength && _bodyValue.hasMatch(value);

  /// Value of the `Cookie` request header.
  String get cookieHeader => '$name=$value';

  bool isExpiredAt(DateTime now) =>
      absoluteExpiry != null && !now.isBefore(absoluteExpiry!);

  @override
  String toString() =>
      'RefreshCredential(transport: ${transport.name}, name: $name, '
      'value: <redacted>, path: $path, obtainedAt: $obtainedAt, '
      'absoluteExpiry: $absoluteExpiry, generation: $generation)';
}
