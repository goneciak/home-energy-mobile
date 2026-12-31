import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:gi_core_api/src/failures/api_failure.dart';
import 'package:gi_core_api/src/remote/cloud_models.dart';
import 'package:gi_core_api/src/remote/gi_cloud_client.dart';
import 'package:gi_core_api/src/remote/remote_session.dart';
import 'package:gi_core_api/src/remote/routed_adapter.dart';

/// `reason` of the [UnreachableFailure]s this adapter raises. Each means the
/// request did not reach the appliance, so a refresh token stays valid and a
/// write did not happen.
abstract final class RemoteFailureReasons {
  static const signInRequired = 'remote-sign-in-required';
  static const accessDenied = 'remote-access-denied';
  static const unavailable = 'remote-unavailable';
}

/// Sends the requests of a GI Core client through the GI Cloud gateway: adds
/// the `gi_remote` cookie of [session] and reads the gateway's own answers.
/// It sits below every interceptor, so the client and its session manager
/// work unchanged.
final class RemoteGatewayAdapter implements ForkableAdapter {
  /// Without [inner] the adapter owns a network one, made by [createInner]
  /// (replaced in tests); an injected [inner] is left open.
  new(
    this.session, {
    HttpClientAdapter? inner,
    HttpClientAdapter Function() createInner = IOHttpClientAdapter.new,
  }) : _inner = inner ?? createInner(),
       _createInner = createInner,
       _ownsInner = inner == null;

  /// A LAN probe waits 1.5 s and 2 s; the way through the cloud needs more.
  static const minConnectTimeout = Duration(seconds: 10);

  /// Above the gateway's own 25 s limit.
  static const minReceiveTimeout = Duration(seconds: 30);

  final RemoteAccessSession session;
  final HttpClientAdapter _inner;
  final HttpClientAdapter Function() _createInner;
  final bool _ownsInner;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final uri = options.uri;
    final pinned = session.origin;
    // The cookie goes to the appliance's own address and nowhere else.
    if (pinned != null && !_sameOrigin(uri, pinned)) {
      throw _notSent(options, RemoteFailureReasons.unavailable);
    }
    final isGet = options.method.toUpperCase() == 'GET';
    final body = requestStream == null
        ? null
        : Uint8List.fromList([
            await for (final chunk in requestStream) ...chunk,
          ]);

    for (var attempt = 0; ; attempt++) {
      final cookie = await _cookie(options);
      final origin = session.origin;
      if (origin == null || !_sameOrigin(uri, origin)) {
        throw _notSent(options, RemoteFailureReasons.unavailable);
      }
      final ResponseBody response;
      try {
        response = await _inner.fetch(
          _prepare(options, cookie, body, isGet: isGet),
          body == null || body.isEmpty ? null : Stream.value(body),
          cancelFuture,
        );
      } on DioException catch (e) {
        throw _transportError(options, e);
      } on SocketException {
        throw _notSent(options, RemoteFailureReasons.unavailable);
      }
      final contentType =
          response.headers['content-type']?.join(',').toLowerCase() ?? '';
      final isHtml = contentType.startsWith('text/html');
      if (response.statusCode == 403 && isHtml) {
        // The gateway refused the cookie and forwarded nothing.
        await response.stream.drain<void>();
        session.invalidate(cookie);
        if (isGet && attempt == 0) continue;
        throw _notSent(options, RemoteFailureReasons.unavailable);
      }
      if (response.statusCode == 401) {
        final bytes = Uint8List.fromList([
          await for (final chunk in response.stream) ...chunk,
        ]);
        if (_isGatewayDenial(bytes)) {
          // Left to the auth interceptor it would look like an expired
          // Core session.
          session.report(RemoteAccessState.accessDenied);
          throw _notSent(options, RemoteFailureReasons.accessDenied);
        }
        session.report(RemoteAccessState.ready);
        return ResponseBody(
          Stream.value(bytes),
          response.statusCode,
          headers: response.headers,
          statusMessage: response.statusMessage,
          isRedirect: response.isRedirect,
        );
      }
      if (response.statusCode == 503 && isHtml) {
        // Offline, or no answer within the gateway's limit: what happened to
        // the request is unknown, so the answer goes on as it is.
        session.report(RemoteAccessState.applianceOffline);
      } else if (response.statusCode < 500) {
        session.report(RemoteAccessState.ready);
      }
      return response;
    }
  }

  /// An adapter of the same [session] whose closing leaves this one working:
  /// it owns a network adapter of its own, or shares an injected one.
  @override
  RemoteGatewayAdapter fork() => RemoteGatewayAdapter(
    session,
    inner: _ownsInner ? null : _inner,
    createInner: _createInner,
  );

  @override
  void close({bool force = false}) {
    if (_ownsInner) _inner.close(force: force);
  }

  Future<String> _cookie(RequestOptions options) async {
    try {
      return await session.ensureSession();
    } on CloudFailure catch (failure) {
      if (failure.kind == CloudFailureKind.tls) {
        throw DioException(
          requestOptions: options,
          error: ApiFailure.tlsUntrusted(host: session.cloud.origin.host),
        );
      }
      throw _notSent(options, switch (failure.kind) {
        CloudFailureKind.signInRequired => RemoteFailureReasons.signInRequired,
        CloudFailureKind.notAuthorized => RemoteFailureReasons.accessDenied,
        _ => RemoteFailureReasons.unavailable,
      });
    }
  }

  /// A copy of [options]: the original may be replayed and must not keep
  /// the cookie.
  static RequestOptions _prepare(
    RequestOptions options,
    String cookie,
    Uint8List? body, {
    required bool isGet,
  }) {
    final headers = <String, Object?>{};
    final cookies = <String>[];
    for (final MapEntry(:key, :value) in options.headers.entries) {
      switch (key.toLowerCase()) {
        case 'cookie':
          cookies.addAll(
            '${value ?? ''}'
                .split(';')
                .map((pair) => pair.trim())
                .where(
                  (pair) =>
                      pair.isNotEmpty && !pair.startsWith('$remoteCookieName='),
                ),
          );
        // The appliance cannot forward these (the gateway answers 502), and
        // the length is set below.
        case 'content-length' ||
            'transfer-encoding' ||
            'expect' ||
            'upgrade' ||
            'keep-alive':
          break;
        default:
          headers[key] = value;
      }
    }
    headers['cookie'] = [...cookies, '$remoteCookieName=$cookie'].join('; ');
    // Never chunked: an exact length, 0 for an empty body.
    if (!isGet) headers['content-length'] = '${body?.length ?? 0}';
    return options.copyWith(
      headers: headers,
      connectTimeout: _atLeast(options.connectTimeout, minConnectTimeout),
      receiveTimeout: _atLeast(options.receiveTimeout, minReceiveTimeout),
      followRedirects: false,
    );
  }

  static Duration _atLeast(Duration? value, Duration minimum) =>
      value == null || value < minimum ? minimum : value;

  static bool _sameOrigin(Uri uri, Uri origin) =>
      uri.scheme == 'https' &&
      uri.host == origin.host &&
      uri.port == origin.port &&
      uri.userInfo.isEmpty;

  static bool _isGatewayDenial(Uint8List bytes) {
    try {
      final body = jsonDecode(utf8.decode(bytes));
      return body is Map &&
          body['message'] == 'NOT_AUTHORIZED' &&
          !body.containsKey('code');
    } on FormatException {
      return false;
    }
  }

  /// Names a connection that was never made, so no screen blames the home
  /// network. Everything else keeps its meaning.
  static DioException _transportError(RequestOptions options, DioException e) {
    final neverSent =
        e.type == DioExceptionType.connectionTimeout ||
        (e.type == DioExceptionType.connectionError &&
            e.error is SocketException);
    return neverSent ? _notSent(options, RemoteFailureReasons.unavailable) : e;
  }

  static DioException _notSent(RequestOptions options, String reason) =>
      DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        error: ApiFailure.unreachable(reason: reason),
      );
}
