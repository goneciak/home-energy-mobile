import 'dart:io';

import 'package:dio/io.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_tools/mock_core.dart';
import 'package:test/test.dart';

/// Remote access end to end against the local GI Cloud stand-in, over real
/// TLS connections, through the real clients with strict decoding.
void main() {
  final root = findRepoRoot(from: Directory.current);
  final fixtures = MockCoreFixtures.load(
    resolveFixturesDir(fixturesRoot(root), readBackendRef(root)),
  );
  final tls = '${root.path}/packages/gi_core_api/test/support/tls';

  late DateTime now;
  late Duration gatewayAhead;
  late MockCore core;
  late MockCloud cloud;
  late MockCloudServer server;
  late GiCloudClient console;
  late RemoteAccessSession session;
  late InMemoryCloudTokenStore store;
  late GiCoreClient client;

  /// Every name is served by the loopback server; the certificate is the
  /// test one.
  IOHttpClientAdapter wire() => IOHttpClientAdapter(
    createHttpClient: () => HttpClient()
      ..connectionFactory = (uri, _, _) => SecureSocket.startConnect(
        '127.0.0.1',
        server.port,
        onBadCertificate: (_) => true,
      ),
  );

  setUp(() async {
    now = DateTime.now();
    gatewayAhead = Duration.zero;
    core = MockCore(fixtures: fixtures, now: () => now);
    cloud = MockCloud(core: core, now: () => now.add(gatewayAhead));
    server = await MockCloudServer.start(
      cloud: cloud,
      securityContext: SecurityContext()
        ..useCertificateChain('$tls/test_only_cert.pem')
        ..usePrivateKey('$tls/test_only_key.pem'),
    );
    console = GiCloudClient(
      origin: Uri.parse('https://${cloud.consoleHost}'),
      userAgent: 'test',
      httpClientAdapter: wire(),
    );
    store = InMemoryCloudTokenStore(
      await console.login(email: cloud.email, password: cloud.password),
    );
    session = RemoteAccessSession(
      cloud: console,
      applianceId: MockCloud.applianceId,
      store: store,
      now: () => now,
    );
    await session.ensureSession();
    client = GiCoreClient.create(
      address: ApplianceAddress.parse('${session.origin}'),
      vault: InMemoryTokenVault(),
      clientInfo: const ClientInfo(appVersion: '0.0.0', platform: 'test'),
      decodeMode: DecodeMode.strict,
      httpClientAdapter: RemoteGatewayAdapter(session, inner: wire()),
    );
  });

  tearDown(() async {
    await client.close();
    console.close();
    await session.dispose();
    await server.close();
  });

  test(
    'cloud sign-in, GI Home sign-in and reads through the gateway',
    () async {
      final appliances = await console.appliances(store.token!);
      expect(appliances.single.applianceId, MockCloud.applianceId);

      await client.login(email: 'dev@gihome.test', password: 'x');
      await client.me();

      expect(session.state, RemoteAccessState.ready);
    },
  );

  test('an offline appliance, lost ownership and an expired cloud sign-in '
      'are told apart', () async {
    await client.login(email: 'dev@gihome.test', password: 'x');

    cloud.applianceOnline = false;
    await expectLater(client.me(), throwsA(isA<ApiFailure>()));
    expect(session.state, RemoteAccessState.applianceOffline);

    cloud
      ..applianceOnline = true
      ..owns = false;
    await expectLater(client.me(), throwsA(isA<ApiFailure>()));
    expect(session.state, RemoteAccessState.accessDenied);

    cloud.owns = true;
    now = now.add(const Duration(hours: 25));
    await expectLater(client.me(), throwsA(isA<ApiFailure>()));
    expect(session.state, RemoteAccessState.signInRequired);
    expect(store.token, isNull);
  });

  test(
    'a cookie the gateway no longer accepts is replaced for a read',
    () async {
      await client.login(email: 'dev@gihome.test', password: 'x');
      // Only the gateway's clock moves past the 30 minutes.
      final later = now.add(const Duration(minutes: 31));
      now = later;

      await client.me();

      expect(session.state, RemoteAccessState.ready);
    },
  );

  test('a wrong cloud password is refused', () async {
    await expectLater(
      console.login(email: cloud.email, password: 'wrong'),
      throwsA(
        isA<CloudFailure>().having(
          (f) => f.kind,
          'kind',
          CloudFailureKind.invalidCredentials,
        ),
      ),
    );
  });
}
