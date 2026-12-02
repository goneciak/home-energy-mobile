import 'dart:io';

import 'package:dio/dio.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_core_api/src/http/dio_factory.dart';
import 'package:gi_core_api/src/http/interceptors.dart';
import 'package:test/test.dart';

import 'support/fake_core.dart';

/// A write (`PUT`, `PATCH`, `POST`, `DELETE`) is sent once per user action.
/// Heating control is safety-critical: a request that failed on the way may
/// well have been executed, so repeating it could act twice. These checks
/// fail when something that could repeat a write is added.
void main() {
  test('only reads are ever retried automatically', () {
    for (final endpoint in GiEndpoints.all) {
      if (endpoint.method != HttpMethod.get) {
        expect(endpoint.maxRetries, 0, reason: '${endpoint.id} is a write');
      }
    }
  });

  test('the HTTP layer has no retry interceptor', () {
    final files = Directory('lib/src/http')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));
    expect(files, isNotEmpty);
    // Re-sending a request means calling `fetch` / `request` again, or a
    // retry package. These are the only places the HTTP layer sends.
    const allowedSends = {
      // The single send of every call (`GiClient` -> Dio).
      'dio_factory.dart': 1,
      // The adapter wrapper: passes the one request on to the real adapter.
      'concurrency_limiter.dart': 1,
      // The replay of a GET the server rejected with 401 (below).
      'interceptors.dart': 1,
    };
    final send = RegExp(
      r'RetryInterceptor|dio_smart_retry|\.fetch<|\.fetch\(|\.request<|'
      r'\.request\(',
    );
    for (final file in files) {
      final name = file.uri.pathSegments.last;
      expect(
        send.allMatches(file.readAsStringSync()),
        hasLength(allowedSends[name] ?? 0),
        reason: '$name may re-send a request',
      );
    }
  });

  test('the one replay is of a GET the server rejected with 401, once', () {
    // Writes are never replayed (ADR 0020); neither is any other status, a
    // lost connection or a second 401.
    final source = File('lib/src/http/interceptors.dart').readAsStringSync();
    expect(
      source,
      contains('status != 401 || options.extra[_replayedKey] == true'),
    );
    expect(RegExp(r'_replayedKey\] = true').allMatches(source), hasLength(1));
    // The method check stands before the only replay.
    expect(
      source.indexOf("options.method.toUpperCase() != 'GET'"),
      allOf(isNonNegative, lessThan(source.indexOf('_dio.fetch<'))),
    );
  });

  test('no write is sent again after a 401, whatever the endpoint', () async {
    final writes = [
      for (final endpoint in GiEndpoints.all)
        if (endpoint.method != HttpMethod.get && endpoint.requiresAuth)
          endpoint,
    ];
    expect(writes, isNotEmpty);
    for (final endpoint in writes) {
      final path = endpoint.path.replaceAll(RegExp(r'\{\w+\}'), 'x');
      final core = FakeCore()
        ..on(
          endpoint.method.verb,
          path,
          (_) => FakeResponse.error(401, 'AUTH_ACCESS_TOKEN_EXPIRED'),
        );
      final tokens = _Tokens();
      final dio = createCoreDio(
        apiBaseUrl: testAddress.apiBaseUrl,
        clientInfo: testClientInfo,
        auth: AuthInterceptor(tokens),
        httpClientAdapter: core,
      );

      await expectLater(
        sendEndpoint(
          dio,
          endpoint,
          pathParams: {
            for (final match in RegExp(r'\{(\w+)\}').allMatches(endpoint.path))
              match.group(1)!: 'x',
          },
        ),
        throwsA(isA<DioException>()),
        reason: endpoint.id,
      );

      expect(core.requests, hasLength(1), reason: endpoint.id);
      expect(tokens.refreshes, 1, reason: endpoint.id);
      dio.close();
    }
  });

  test('retries live in one place, the client, and are bounded by the '
      'endpoint catalog', () {
    final source = File('lib/src/gi_core_client.dart').readAsStringSync();
    expect(
      RegExp(r'attempt >= endpoint\.maxRetries').allMatches(source),
      hasLength(1),
    );
  });
}

/// A session that always has a token and counts the refreshes asked for.
final class _Tokens implements AccessTokenSource {
  int refreshes = 0;

  @override
  Future<String> accessToken() async => 'access-1';

  @override
  Future<String> ensureFresh({
    bool force = false,
    String? rejectedToken,
  }) async {
    refreshes++;
    return 'access-2';
  }

  @override
  Future<bool> invalidate(
    SessionLostReason reason, {
    String? rejectedToken,
  }) async => false;
}
