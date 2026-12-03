import 'dart:io';

import 'package:dio/dio.dart';
import 'package:gi_core_api/src/auth/refresh_cookie.dart';
import 'package:gi_core_api/src/failures/failure_mapping.dart';
import 'package:gi_core_api/src/remote/cloud_models.dart';

/// Name of the cookie that opens the remote gateway.
const remoteCookieName = 'gi_remote';

/// The few GI Cloud calls remote access needs, against the console address
/// the user entered (it forwards `/api/*` to GI Cloud).
///
/// `https` only, redirects never followed, nothing logged and nothing
/// retried. Every method throws [CloudFailure] and nothing else.
final class GiCloudClient {
  new({
    required Uri origin,
    String? userAgent,
    HttpClientAdapter? httpClientAdapter,
  }) : origin = parseCloudOrigin(origin.toString()),
       _dio = Dio(
         BaseOptions(
           connectTimeout: const Duration(seconds: 10),
           sendTimeout: const Duration(seconds: 20),
           receiveTimeout: const Duration(seconds: 30),
           followRedirects: false,
           maxRedirects: 0,
           validateStatus: (_) => true,
           headers: {'accept': 'application/json', 'user-agent': ?userAgent},
         ),
       ) {
    if (httpClientAdapter != null) _dio.httpClientAdapter = httpClientAdapter;
  }

  /// The console origin.
  final Uri origin;
  final Dio _dio;

  /// `POST /api/v1/users/login`. The password is sent once and kept nowhere.
  Future<CloudToken> login({
    required String email,
    required String password,
  }) async {
    final response = await _send(
      'POST',
      _api('/users/login'),
      data: {'email': email, 'password': password},
    );
    switch (response.statusCode) {
      case 200 || 201:
        if (response.data case {'sessionToken': final String token}) {
          try {
            return CloudToken.fromJwt(token);
          } on FormatException {
            // Below.
          }
        }
        throw _unexpected(response);
      // 400: the address does not pass the server's validation.
      case 400 || 401:
        throw const CloudFailure(CloudFailureKind.invalidCredentials);
      default:
        throw _failure(response);
    }
  }

  /// `GET /api/v1/appliances/mine`: the active appliances, each once.
  Future<List<CloudAppliance>> appliances(CloudToken token) async {
    final response = await _send('GET', _api('/appliances/mine'), token: token);
    final body = response.data;
    if (response.statusCode != 200) throw _failure(response);
    if (body is! List) throw _unexpected(response);
    final owner = <String, bool>{};
    for (final row in body) {
      if (row case {'applianceId': final String id, 'status': 'ACTIVE'}
          when applianceIdPattern.hasMatch(id)) {
        owner[id] = (owner[id] ?? false) || row['role'] == 'OWNER';
      }
    }
    return [
      for (final MapEntry(:key, :value) in owner.entries)
        CloudAppliance(applianceId: key, isOwner: value),
    ];
  }

  /// `POST /api/v1/appliances/{id}/remote-session`: a one-time address on the
  /// appliance's own host. The answer is validated ([isRemoteOrigin], only
  /// the `rat` query) before anything is sent to it. Use it once; it is a
  /// secret.
  Future<Uri> remoteSession(CloudToken token, String applianceId) async {
    if (!applianceIdPattern.hasMatch(applianceId)) {
      throw const CloudFailure(CloudFailureKind.unexpected);
    }
    final response = await _send(
      'POST',
      _api('/appliances/$applianceId/remote-session'),
      token: token,
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw _failure(response);
    }
    if (response.data case {'url': final String raw}) {
      final url = Uri.tryParse(raw);
      if (url != null &&
          isRemoteOrigin(
            Uri(
              scheme: url.scheme,
              userInfo: url.userInfo,
              host: url.host,
              port: url.hasPort ? url.port : null,
            ),
            origin,
            applianceId,
          ) &&
          (url.path.isEmpty || url.path == '/') &&
          !url.hasFragment &&
          url.queryParametersAll.keys.join(',') == 'rat' &&
          (url.queryParameters['rat'] ?? '').isNotEmpty) {
        return url;
      }
    }
    throw _unexpected(response);
  }

  /// Exchanges the address of [remoteSession] for the `gi_remote` cookie.
  /// The redirect of the answer is not followed.
  Future<String> exchange(Uri url) async {
    final response = await _send('GET', url, plain: true);
    if (response.statusCode == 302) {
      final cookies = RefreshCookieCodec.parseAll(
        response.headers['set-cookie'] ?? const [],
      );
      for (final cookie in cookies) {
        if (cookie.name == remoteCookieName && cookie.value.isNotEmpty) {
          return cookie.value;
        }
      }
    }
    // A refused link says nothing about the account.
    throw response.statusCode == 403
        ? _unexpected(response)
        : _failure(response);
  }

  void close() => _dio.close(force: true);

  Uri _api(String path) => origin.replace(path: '/api/v1$path');

  Future<Response<Object?>> _send(
    String method,
    Uri uri, {
    CloudToken? token,
    Object? data,
    bool plain = false,
  }) async {
    try {
      return await _dio.requestUri<Object?>(
        uri,
        data: data,
        options: Options(
          method: method,
          responseType: plain ? ResponseType.plain : ResponseType.json,
          headers: {
            if (token != null) 'authorization': 'Bearer ${token.value}',
            // Never chunked: an empty POST says so.
            if (method == 'POST' && data == null) 'content-length': '0',
          },
        ),
      );
    } on DioException catch (e) {
      // The exception itself holds the request, secrets included: only the
      // kind leaves this method.
      throw CloudFailure(
        e.type == DioExceptionType.badCertificate || e.error is TlsException
            ? CloudFailureKind.tls
            : e.error is FormatException
            ? CloudFailureKind.unexpected
            : CloudFailureKind.unreachable,
      );
    }
  }

  static CloudFailure _unexpected(Response<Object?> response) => CloudFailure(
    CloudFailureKind.unexpected,
    statusCode: response.statusCode,
  );

  static CloudFailure _failure(Response<Object?> response) {
    final status = response.statusCode ?? 0;
    return CloudFailure(
      switch (status) {
        401 => CloudFailureKind.signInRequired,
        403 => CloudFailureKind.notAuthorized,
        429 => CloudFailureKind.rateLimited,
        >= 500 => CloudFailureKind.unreachable,
        _ => CloudFailureKind.unexpected,
      },
      statusCode: status,
      retryAfter: status == 429 ? parseRetryAfter(response.headers) : null,
    );
  }
}
