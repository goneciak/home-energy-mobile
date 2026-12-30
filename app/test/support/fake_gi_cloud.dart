import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'fake_core_adapter.dart';

const testApplianceId = '3f2b8c1e-9a47-4d52-8e6b-1c0a5f7d2e90';
const testConsole = 'https://console.gi.test';
const testRemoteOrigin = 'https://$testApplianceId.remote.gi.test';

/// A test value, not a real password.
const testCloudPassword = 'cloud-pass-for-tests';

String testCloudJwt(DateTime expiresAt) {
  String part(Object json) =>
      base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  final exp = expiresAt.millisecondsSinceEpoch ~/ 1000;
  return '${part({'alg': 'HS256'})}.${part({'sub': 'u', 'exp': exp})}.sig';
}

/// GI Cloud and its gateway in front of [core]: the console on one host, the
/// appliance on its own, reachable only with the `gi_remote` cookie.
final class FakeGiCloud implements HttpClientAdapter {
  new(this.core);

  final FakeCoreAdapter core;
  final requests = <RequestOptions>[];
  final _cookies = <String>{};
  int _minted = 0;
  bool offline = false;

  /// Nothing answers in the home network (the phone is elsewhere).
  bool lanDown = false;

  /// What answers on the home address instead of [core], e.g. another
  /// appliance on another Wi-Fi.
  HttpClientAdapter? lanStandIn;

  /// What was tried in the home network.
  final lanRequests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final uri = options.uri;
    if (uri.host == Uri.parse(testConsole).host) {
      final body = requestStream == null
          ? ''
          : utf8.decode(await requestStream.expand((c) => c).toList());
      if (uri.path == '/api/v1/users/login') {
        if (!body.contains(testCloudPassword)) {
          return jsonReply({
            'statusCode': 401,
            'code': 'INVALID_CREDENTIALS',
          }, status: 401);
        }
        return jsonReply({
          'userId': 'u',
          'sessionToken': testCloudJwt(
            DateTime.now().add(const Duration(hours: 24)),
          ),
        }, status: 201);
      }
      if (uri.path == '/api/v1/appliances/mine') {
        return jsonReply([
          {
            'applianceId': testApplianceId,
            'status': 'ACTIVE',
            'role': 'OWNER',
            'grantedAt': '2026-11-01T00:00:00.000Z',
          },
        ]);
      }
      return jsonReply({
        'url': '$testRemoteOrigin/?rat=rat-${++_minted}',
      }, status: 201);
    }
    if (uri.host != Uri.parse(testRemoteOrigin).host) {
      // The home network.
      lanRequests.add(options);
      if (lanDown) {
        throw DioException.connectionError(
          requestOptions: options,
          reason: 'no route to host',
        );
      }
      if (lanStandIn case final other?) {
        return await other.fetch(options, requestStream, cancelFuture);
      }
      return await core.fetch(options, requestStream, cancelFuture);
    }
    if (uri.queryParameters['rat'] case final rat?) {
      _cookies.add(rat);
      return ResponseBody.fromString(
        'Found. Redirecting to /',
        302,
        headers: {
          'location': ['/'],
          'set-cookie': [
            'gi_remote=$rat; Max-Age=1800; Path=/; HttpOnly; Secure',
          ],
        },
      );
    }
    final cookie = RegExp('(?:^|; )gi_remote=([^;]+)')
        .firstMatch('${options.headers['cookie'] ?? ''}')
        ?.group(1);
    if (!_cookies.contains(cookie)) {
      return htmlReply('<html>Remote session expired</html>', status: 403);
    }
    if (offline) return htmlReply('<html>offline</html>', status: 503);
    return await core.fetch(options, requestStream, cancelFuture);
  }

  @override
  void close({bool force = false}) {}
}
