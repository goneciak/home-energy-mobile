import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:test/test.dart';

import 'support/fake_core.dart';
import 'support/fake_gateway.dart';

/// A GI Core client on the remote address, through the gateway adapter.
void main() {
  final now = DateTime.utc(2026, 11, 17, 12);
  final refresh1 = testCookieValue1;
  late FakeGateway gateway;
  late InMemoryCloudTokenStore store;
  late RemoteAccessSession session;
  late InMemoryTokenVault vault;
  late List<String> log;
  late GiCoreClient client;

  Map<String, Object?> mobile(Map<String, dynamic> body) => {
    ...body,
    'refreshToken': refresh1,
    'refreshExpiresIn': 2592000,
  };

  setUp(() {
    gateway = FakeGateway(now: () => now);
    gateway.core = (r) => switch (r.uri.path) {
      '/api/v1/auth/login' => jsonAnswer(mobile(loginBody())),
      '/api/v1/auth/refresh' => jsonAnswer(mobile(refreshBody('access-2'))),
      '/api/v1/auth/logout' => ResponseBody.fromString('', 204),
      _ => jsonAnswer({'status': 'ok'}),
    };
    store = InMemoryCloudTokenStore(
      CloudToken.fromJwt(fakeJwt(now.add(const Duration(hours: 24)))),
    );
    session = RemoteAccessSession(
      cloud: GiCloudClient(origin: consoleOrigin, httpClientAdapter: gateway),
      applianceId: applianceId,
      store: store,
      origin: remoteOrigin,
      now: () => now,
    );
    vault = InMemoryTokenVault();
    log = [];
    client = GiCoreClient.create(
      address: ApplianceAddress.parse('$remoteOrigin'),
      vault: vault,
      clientInfo: const ClientInfo(appVersion: '1', platform: 'test'),
      httpClientAdapter: RemoteGatewayAdapter(session, inner: gateway),
      now: () => now,
      log: log.add,
      retryBackoff: (_) => Duration.zero,
    );
  });

  tearDown(() => client.close());

  Future<void> login() async {
    await client.login(email: 'a@b.test', password: 'secret-password');
  }

  Future<RefreshCredential> credential() async =>
      ((await vault.read()) as VaultPresent).credential;

  test('requests carry the cookie, with LAN timeouts raised', () async {
    await login();

    final sent = gateway.forwarded.single;
    expect(sent.header('cookie'), 'gi_remote=rat-1');
    expect(sent.header('x-gi-client'), 'mobile');
    expect(sent.header('content-length'), '${sent.body!.length}');
    expect(
      sent.options.connectTimeout,
      greaterThanOrEqualTo(const Duration(seconds: 10)),
    );
    expect(
      sent.options.receiveTimeout,
      greaterThanOrEqualTo(const Duration(seconds: 30)),
    );
  });

  test(
    'the cookie is merged into the refresh cookie, old one replaced',
    () async {
      await login();
      await client.session.ensureFresh(force: true);

      final refresh = gateway.forwarded.last;
      expect(refresh.uri.path, '/api/v1/auth/refresh');
      expect(
        refresh.header('cookie'),
        'gi_refresh_token=$refresh1; gi_remote=rat-1',
      );
    },
  );

  test('403 page: a GET is sent once more with a new cookie', () async {
    await login();
    gateway.cookies.clear();
    gateway.forwarded.clear();

    await client.healthLive();

    expect(gateway.minted, 2);
    expect(gateway.forwarded, hasLength(1));
  });

  test(
    '403 page on a write: not sent again, and reported as not sent',
    () async {
      await login();
      gateway.cookies.clear();
      gateway.requests.clear();

      await expectLater(
        client.session.ensureFresh(force: true),
        throwsA(isA<UnreachableFailure>()),
      );

      expect(gateway.to('/api/v1/auth/refresh'), hasLength(1));
      expect(client.session.isRefreshAmbiguous, isFalse);
      expect((await credential()).value, refresh1);
      // The next demand gets a new cookie.
      await client.session.ensureFresh(force: true);
      expect(gateway.minted, 2);
    },
  );

  test('401 NOT_AUTHORIZED neither refreshes nor drops the session', () async {
    await login();
    gateway.routes['/api/v1/devices'] = (_) =>
        jsonAnswer({'statusCode': 401, 'message': 'NOT_AUTHORIZED'}, 401);

    await expectLater(client.devices(), throwsA(isA<UnreachableFailure>()));

    expect(gateway.to('/api/v1/auth/refresh'), isEmpty);
    expect(await vault.read(), isA<VaultPresent>());
    expect(session.state, RemoteAccessState.accessDenied);
  });

  test('a Core 401 still reaches the session manager', () async {
    await login();
    gateway.routes['/api/v1/devices'] = (_) => jsonAnswer({
      'statusCode': 401,
      'code': 'AUTH_SESSION_REVOKED',
      'message': 'AUTH_SESSION_REVOKED',
    }, 401);

    await expectLater(client.devices(), throwsA(isA<SessionLostFailure>()));
  });

  test('503 page passes through: offline, outcome unknown', () async {
    await login();
    gateway.core = (_) => htmlAnswer(503);

    await expectLater(
      client.session.ensureFresh(force: true),
      throwsA(isA<ServerFailure>()),
    );

    expect(session.state, RemoteAccessState.applianceOffline);
    expect(client.session.isRefreshAmbiguous, isTrue);
  });

  test('an expired cloud sign-in keeps the Core session', () async {
    await login();
    await session.signOut();
    gateway.requests.clear();

    await expectLater(
      client.session.ensureFresh(force: true),
      throwsA(
        isA<UnreachableFailure>().having(
          (f) => f.reason,
          'reason',
          RemoteFailureReasons.signInRequired,
        ),
      ),
    );

    expect(gateway.requests, isEmpty);
    expect(client.session.isRefreshAmbiguous, isFalse);
    expect(await vault.read(), isA<VaultPresent>());
  });

  test('the cookie never goes to another origin', () async {
    final adapter = RemoteGatewayAdapter(session, inner: gateway);
    await session.ensureSession();
    gateway.requests.clear();
    for (final url in [
      'https://attacker.test/api/v1/devices',
      'http://${remoteOrigin.host}/api/v1/devices',
      'https://${remoteOrigin.host}:8443/api/v1/devices',
    ]) {
      await expectLater(
        Dio().apply(adapter).get<Object?>(url),
        throwsA(isA<DioException>()),
      );
    }
    expect(gateway.requests, isEmpty);
  });

  test('no secret reaches the log', () async {
    await login();
    await client.session.ensureFresh(force: true);
    final text = log.join('\n');
    for (final secret in [
      'secret-password',
      'rat-1',
      refresh1,
      store.token!.value,
    ]) {
      expect(text, isNot(contains(secret)));
    }
  });

  test(
    'closing the client lets a refresh in flight over its own transport end',
    () async {
      final wires = <_OwnedWire>[];
      final replaced = GiCoreClient.create(
        address: ApplianceAddress.parse('$remoteOrigin'),
        vault: vault,
        clientInfo: const ClientInfo(appVersion: '1', platform: 'test'),
        httpClientAdapter: RemoteGatewayAdapter(
          session,
          createInner: () {
            wires.add(_OwnedWire(gateway));
            return wires.last;
          },
        ),
        now: () => now,
      );
      await replaced.login(email: 'a@b.test', password: 'secret-password');
      final answer = Completer<ResponseBody>();
      final arrived = Completer<void>();
      gateway.core = (r) {
        arrived.complete();
        return answer.future;
      };

      final refresh = replaced.session.ensureFresh(force: true);
      await arrived.future;
      await replaced.close();
      answer.complete(
        jsonAnswer({
          ...refreshBody('access-2'),
          'refreshToken': testCookieValue2,
          'refreshExpiresIn': 2592000,
        }),
      );

      await refresh;
      expect((await credential()).value, testCookieValue2);
      await pumpEventQueue();
      expect(wires.where((w) => !w.closed.isCompleted), isEmpty);
    },
  );

  test(
    'on the wire every write has an exact length and is not chunked',
    () async {
      final context = SecurityContext()
        ..useCertificateChain('test/support/tls/test_only_cert.pem')
        ..usePrivateKey('test/support/tls/test_only_key.pem');
      final server = await HttpServer.bindSecure('127.0.0.1', 0, context);
      addTearDown(() => server.close(force: true));
      final seen = <String>[];
      server.listen((request) async {
        final body = await utf8.decodeStream(request);
        seen.add(
          '${request.method} ${request.headers.value('content-length')} '
          '${request.headers.value('transfer-encoding')} ${body.length}',
        );
        request.response.statusCode = 204;
        await request.response.close();
      });
      final wire = IOHttpClientAdapter(
        createHttpClient: () => HttpClient()
          ..connectionFactory = (uri, _, _) => SecureSocket.startConnect(
            '127.0.0.1',
            server.port,
            onBadCertificate: (_) => true,
          ),
      );
      await session.ensureSession();
      final dio = Dio().apply(RemoteGatewayAdapter(session, inner: wire));

      await dio.post<Object?>('$remoteOrigin/a');
      await dio.delete<Object?>('$remoteOrigin/b');
      await dio.post<Object?>('$remoteOrigin/c', data: {'x': 'zażółć'});
      await dio.patch<Object?>(
        '$remoteOrigin/d',
        data: Stream<Uint8List>.value(Uint8List.fromList([1, 2, 3])),
      );

      expect(seen, [
        'POST 0 null 0',
        // dart:io leaves the zero length of a DELETE out; without either
        // header the request has no body, and nothing is chunked.
        'DELETE null null 0',
        'POST ${utf8.encode(jsonEncode({'x': 'zażółć'})).length} null 14',
        'PATCH 3 null 3',
      ]);
    },
  );
}

/// A network adapter that behaves like the real one once force-closed: the
/// request in flight is cut and no further one is sent.
final class _OwnedWire implements HttpClientAdapter {
  new(this._gateway);

  final FakeGateway _gateway;
  final closed = Completer<void>();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    if (closed.isCompleted) throw StateError('adapter was closed');
    return Future.any([
      _gateway.fetch(options, requestStream, cancelFuture),
      closed.future.then<ResponseBody>(
        (_) => throw const SocketException('closed'),
      ),
    ]);
  }

  @override
  void close({bool force = false}) {
    if (!closed.isCompleted) closed.complete();
  }
}

extension on Dio {
  Dio apply(HttpClientAdapter adapter) => this..httpClientAdapter = adapter;
}
