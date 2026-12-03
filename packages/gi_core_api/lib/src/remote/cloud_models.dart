import 'dart:convert';

import 'package:meta/meta.dart';

/// Appliance ids are UUIDs (GI Cloud database ids); they become the first
/// label of a host name, so nothing else is accepted.
final applianceIdPattern = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
);

/// Normalises a GI Cloud console address to its `https` origin. A missing
/// scheme means `https`; a path (a pasted page address), query and fragment
/// are dropped. Throws [FormatException] for anything else, `http` included:
/// the cloud password never travels unencrypted.
Uri parseCloudOrigin(String input) {
  var text = input.trim();
  if (text.isEmpty) throw const FormatException('Empty address');
  if (!text.contains('://')) text = 'https://$text';
  final uri = Uri.tryParse(text);
  if (uri == null ||
      uri.scheme.toLowerCase() != 'https' ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty) {
    throw const FormatException('Invalid GI Cloud address');
  }
  return Uri(
    scheme: 'https',
    host: uri.host.toLowerCase(),
    port: uri.hasPort ? uri.port : null,
  );
}

/// The domain the remote addresses of the console on [cloudOrigin] must lie
/// in: its host without the first label (`console.example.com` →
/// `example.com`), or the whole host when only a bare domain would be left.
String remoteParentDomain(Uri cloudOrigin) {
  final labels = cloudOrigin.host.split('.');
  return labels.length > 2 ? labels.skip(1).join('.') : cloudOrigin.host;
}

/// Whether [origin] may be the remote address of appliance [applianceId]
/// behind the console on [cloudOrigin]: `https`, no port, host
/// `<applianceId>.<something>.<parent domain of the console>`.
bool isRemoteOrigin(Uri origin, Uri cloudOrigin, String applianceId) {
  if (!applianceIdPattern.hasMatch(applianceId) ||
      origin.scheme != 'https' ||
      origin.userInfo.isNotEmpty ||
      origin.hasPort ||
      !origin.host.startsWith('$applianceId.')) {
    return false;
  }
  final rest = origin.host.substring(applianceId.length + 1);
  return rest.endsWith('.${remoteParentDomain(cloudOrigin)}');
}

/// A GI Cloud sign-in: a bearer token valid until [expiresAt] (24 h, there is
/// no refresh). A secret; only secure storage may keep it.
@immutable
final class CloudToken {
  const new({required this.value, required this.expiresAt});

  /// Reads the expiry from the `exp` claim of the JWT [value]. Throws
  /// [FormatException] when there is none. The signature is the server's
  /// business.
  factory fromJwt(String value) {
    final parts = value.split('.');
    if (parts.length != 3) throw const FormatException('not a JWT');
    final payload = jsonDecode(
      utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
    );
    if (payload case {'exp': final num exp}) {
      return CloudToken(
        value: value,
        expiresAt: DateTime.fromMillisecondsSinceEpoch(
          exp.toInt() * 1000,
          isUtc: true,
        ),
      );
    }
    throw const FormatException('JWT without exp');
  }

  static CloudToken? tryFromJson(Object? json) {
    if (json
        case {'token': final String value, 'expiresAt': final String expiresAt}
        when value.isNotEmpty) {
      final at = DateTime.tryParse(expiresAt);
      if (at != null) return CloudToken(value: value, expiresAt: at);
    }
    return null;
  }

  final String value;
  final DateTime expiresAt;

  bool isExpiredAt(DateTime now) => !now.isBefore(expiresAt);

  Map<String, Object?> toJson() => {
    'token': value,
    'expiresAt': expiresAt.toUtc().toIso8601String(),
  };

  @override
  String toString() => 'CloudToken(<redacted>, expires $expiresAt)';
}

/// An appliance the signed-in cloud account may reach remotely.
@immutable
final class CloudAppliance {
  const new({required this.applianceId, required this.isOwner});

  final String applianceId;

  /// `OWNER`; otherwise service access.
  final bool isOwner;
}

/// Why a GI Cloud call failed.
enum CloudFailureKind {
  /// Wrong e-mail or password.
  invalidCredentials,

  /// Too many sign-in attempts.
  rateLimited,

  /// The cloud token is missing, expired or refused.
  signInRequired,

  /// The account has no access to the appliance.
  notAuthorized,

  /// GI Cloud could not be reached, or answered with a server error.
  unreachable,

  /// The certificate was not accepted. Never bypassed.
  tls,

  /// An answer that is not GI Cloud's.
  unexpected,
}

/// The one error [CloudFailureKind]s travel in. It carries no address, token
/// or body, so it is safe to log.
final class CloudFailure implements Exception {
  const new(this.kind, {this.retryAfter, this.statusCode});

  final CloudFailureKind kind;
  final Duration? retryAfter;
  final int? statusCode;

  @override
  String toString() =>
      'CloudFailure(${kind.name}'
      '${statusCode == null ? '' : ', HTTP $statusCode'})';
}
