import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:gi_tools/src/mock_core/mock_core.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

/// A local stand-in for GI Cloud and its remote access gateway in front of a
/// [MockCore], told apart by the `Host` header like the real one:
///
/// - the console host signs in, lists the appliance and hands out remote
///   access links;
/// - `<applianceId>.<remoteDomain>` exchanges the link for the `gi_remote`
///   cookie (30 minutes, never extended) and forwards everything else to the
///   appliance, without the cookie, `Host`, `Connection` and
///   `Content-Length`.
///
/// Refusals of the appliance host are HTML pages, as in the browser. The
/// accounts and tokens are made up for local use.
final class MockCloud {
  new({
    required this.core,
    this.consoleHost = 'console.gi.test',
    this.remoteDomain = 'remote.gi.test',
    this.email = 'owner@gi.test',
    this.password = 'mock-cloud-password',
    DateTime Function()? now,
    Random? random,
  }) : _now = now ?? DateTime.now,
       _random = random ?? Random.secure();

  static const applianceId = '3f2b8c1e-9a47-4d52-8e6b-1c0a5f7d2e90';
  static const sessionLifetime = Duration(hours: 24);
  static const remoteLifetime = Duration(minutes: 30);
  static const loginsPerMinute = 5;

  final MockCore core;
  final String consoleHost;
  final String remoteDomain;
  final String email;
  final String password;
  final DateTime Function() _now;
  final Random _random;

  /// Whether the appliance is connected to the relay.
  bool applianceOnline = true;

  /// Whether the account still owns the appliance.
  bool owns = true;

  final _sessions = <String, DateTime>{};
  final _remoteTokens = <String, DateTime>{};
  final _logins = <DateTime>[];

  String get applianceHost => '$applianceId.$remoteDomain';

  Handler get handler => _handle;

  Future<Response> _handle(Request request) async {
    final host = request.requestedUri.host;
    if (host == consoleHost) return await _console(request);
    if (host == applianceHost) return await _gateway(request);
    return Response.notFound(null);
  }

  Future<Response> _console(Request request) async {
    final path = request.requestedUri.path;
    if (request.method == 'POST' && path == '/api/v1/users/login') {
      return await _login(request);
    }
    final authorization = request.headers['authorization'] ?? '';
    if (!authorization.startsWith('Bearer ')) {
      return _error(401, 'MISSING_SESSION_TOKEN');
    }
    final expiresAt = _sessions[authorization.substring(7)];
    if (expiresAt == null || !_now().isBefore(expiresAt)) {
      return _error(401, 'INVALID_SESSION_TOKEN');
    }
    if (request.method == 'GET' && path == '/api/v1/appliances/mine') {
      return _json(200, [
        if (owns)
          {
            'applianceId': applianceId,
            'status': 'ACTIVE',
            'role': 'OWNER',
            'grantedAt': '2026-11-01T00:00:00.000Z',
          },
      ]);
    }
    if (request.method == 'POST' &&
        path == '/api/v1/appliances/$applianceId/remote-session') {
      if (!owns) return _notAuthorized();
      final token = _secret();
      _remoteTokens[token] = _now().add(remoteLifetime);
      return _json(201, {'url': 'https://$applianceHost/?rat=$token'});
    }
    return _json(404, {'statusCode': 404, 'message': 'Not Found'});
  }

  Future<Response> _login(Request request) async {
    final now = _now();
    _logins.removeWhere((at) => now.difference(at).inSeconds >= 60);
    if (_logins.length >= loginsPerMinute) {
      return _json(
        429,
        {'statusCode': 429, 'message': 'ThrottlerException'},
        headers: {'retry-after': '60'},
      );
    }
    _logins.add(now);
    Object? body;
    try {
      body = jsonDecode(await request.readAsString());
    } on FormatException {
      body = null;
    }
    if (body case {'email': final String e, 'password': final String p}
        when e == email && p == password) {
      final expiresAt = now.add(sessionLifetime);
      final exp = expiresAt.millisecondsSinceEpoch ~/ 1000;
      String part(Object json) =>
          base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
      final token =
          '${part({'alg': 'HS256'})}.'
          '${part({'sub': 'mock-user', 'exp': exp})}.'
          '${_secret()}';
      _sessions[token] = expiresAt;
      return _json(201, {'userId': 'mock-user', 'sessionToken': token});
    }
    return _error(401, 'INVALID_CREDENTIALS');
  }

  Future<Response> _gateway(Request request) async {
    final uri = request.requestedUri;
    if (uri.queryParameters['rat'] case final rat? when rat.isNotEmpty) {
      if (!_accepts(rat)) {
        return _html(403, 'Invalid or expired remote access link');
      }
      final query = {...uri.queryParametersAll}..remove('rat');
      return Response(
        302,
        headers: {
          'location': query.isEmpty
              ? uri.path
              : '${uri.path}?${Uri(queryParameters: query).query}',
          'set-cookie':
              'gi_remote=$rat; Max-Age=${remoteLifetime.inSeconds}; Path=/; '
              'HttpOnly; Secure; SameSite=Lax',
        },
      );
    }
    final cookies = [
      for (final pair in (request.headers['cookie'] ?? '').split(';'))
        if (pair.trim().isNotEmpty) pair.trim(),
    ];
    final remote = [
      for (final pair in cookies)
        if (pair.startsWith('gi_remote=')) pair.substring(10),
    ];
    if (remote.isEmpty || !_accepts(remote.first)) {
      return _html(403, 'Remote session expired');
    }
    // The relay session behind the gateway checks the ownership.
    if (!owns) return _notAuthorized();
    if (!applianceOnline) return _html(503, 'Appliance offline');
    final rest = [
      for (final pair in cookies)
        if (!pair.startsWith('gi_remote=')) pair,
    ].join('; ');
    final response = await core.handler(
      request.change(
        headers: {
          'host': null,
          'connection': null,
          'content-length': null,
          'cookie': rest.isEmpty ? null : rest,
        },
      ),
    );
    return response.change(
      headers: {
        'connection': null,
        'keep-alive': null,
        'transfer-encoding': null,
        'content-encoding': null,
        'upgrade': null,
      },
    );
  }

  bool _accepts(String token) {
    final expiresAt = _remoteTokens[token];
    return expiresAt != null && _now().isBefore(expiresAt);
  }

  String _secret() => base64Url
      .encode([for (var i = 0; i < 24; i++) _random.nextInt(256)])
      .replaceAll('=', '');

  Response _notAuthorized() =>
      _json(401, {'statusCode': 401, 'message': 'NOT_AUTHORIZED'});

  Response _error(int status, String code) =>
      _json(status, {'statusCode': status, 'code': code, 'message': code});

  Response _json(
    int status,
    Object body, {
    Map<String, String> headers = const {},
  }) => Response(
    status,
    body: jsonEncode(body),
    headers: {'content-type': 'application/json; charset=utf-8', ...headers},
  );

  Response _html(int status, String title) => Response(
    status,
    body: '<!doctype html><html><body><h1>$title</h1></body></html>',
    headers: {'content-type': 'text/html; charset=utf-8'},
  );
}

/// [MockCloud] over TLS on a loopback port. The caller supplies the
/// certificate and points the console and appliance names at the port.
final class MockCloudServer {
  new _(this._server, this.cloud);

  static Future<MockCloudServer> start({
    required MockCloud cloud,
    required SecurityContext securityContext,
    int port = 0,
  }) async => MockCloudServer._(
    await shelf_io.serve(
      cloud.handler,
      InternetAddress.loopbackIPv4,
      port,
      securityContext: securityContext,
    ),
    cloud,
  );

  final HttpServer _server;
  final MockCloud cloud;

  int get port => _server.port;

  Future<void> close() => _server.close(force: true);
}
