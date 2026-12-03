import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

const applianceId = '3f2b8c1e-9a47-4d52-8e6b-1c0a5f7d2e90';
final Uri consoleOrigin = Uri.parse('https://console.gi.test');
final Uri remoteOrigin = Uri.parse('https://$applianceId.remote.gi.test');

String fakeJwt(DateTime expiresAt, [String subject = 'user']) {
  String part(Object json) =>
      base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  final exp = expiresAt.millisecondsSinceEpoch ~/ 1000;
  return '${part({'alg': 'HS256'})}.${part({'sub': subject, 'exp': exp})}.sig';
}

final class Seen {
  new(this.options, this.body);

  final RequestOptions options;
  final List<int>? body;

  String get method => options.method;
  Uri get uri => options.uri;
  String get route => '$method ${uri.host}${uri.path}';

  String? header(String name) {
    for (final MapEntry(:key, :value) in options.headers.entries) {
      if (key.toLowerCase() == name.toLowerCase()) return value?.toString();
    }
    return null;
  }
}

ResponseBody jsonAnswer(
  Object? body, [
  int status = 200,
  Map<String, List<String>> headers = const {},
]) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    'content-type': ['application/json; charset=utf-8'],
    ...headers,
  },
);

ResponseBody htmlAnswer(int status) => ResponseBody.fromString(
  '<!doctype html><html><body><h1>gateway</h1></body></html>',
  status,
  headers: {
    'content-type': ['text/html; charset=utf-8'],
  },
);

/// GI Cloud behind the console and the gateway on the appliance's host, as an
/// adapter. [core] answers what the gateway forwards.
final class FakeGateway implements HttpClientAdapter {
  new({required this.now});

  final DateTime Function() now;
  final List<Seen> requests = [];
  FutureOr<ResponseBody> Function(Seen request) core = (_) => jsonAnswer({});

  /// Overrides, by path.
  final Map<String, FutureOr<ResponseBody> Function(Seen)> routes = {};

  /// The cookie values the gateway accepts.
  final Set<String> cookies = {};
  int minted = 0;
  String? remoteUrl;

  List<Seen> to(String path) => [
    for (final r in requests)
      if (r.uri.path == path) r,
  ];

  /// What reached the appliance.
  final List<Seen> forwarded = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final body = requestStream == null
        ? null
        : await requestStream.expand((c) => c).toList();
    final seen = Seen(options, body);
    requests.add(seen);
    final override = routes[seen.uri.path];
    if (override != null) return await override(seen);
    if (seen.uri.host == consoleOrigin.host) {
      if (seen.uri.path == '/api/v1/users/login') {
        return jsonAnswer({
          'userId': 'u',
          'sessionToken': fakeJwt(now().add(const Duration(hours: 24))),
        }, 201);
      }
      if (seen.uri.path.endsWith('/remote-session')) {
        minted++;
        return jsonAnswer({
          'url': remoteUrl ?? '$remoteOrigin/?rat=rat-$minted',
        }, 201);
      }
      return jsonAnswer({'statusCode': 404}, 404);
    }
    final rat = seen.uri.queryParameters['rat'];
    if (rat != null) {
      cookies.add(rat);
      return ResponseBody.fromString(
        'Found. Redirecting to /',
        302,
        headers: {
          'location': ['/'],
          'set-cookie': [_remoteCookie(rat)],
        },
      );
    }
    final cookie = RegExp('(?:^|; )gi_remote=([^;]+)')
        .firstMatch(seen.header('cookie') ?? '')
        ?.group(1);
    if (cookie == null || !cookies.contains(cookie)) return htmlAnswer(403);
    forwarded.add(seen);
    return await core(seen);
  }

  @override
  void close({bool force = false}) {}
}

String _remoteCookie(String value) =>
    'gi_remote=$value; Max-Age=1800; Path=/; HttpOnly; Secure; SameSite=Lax';
