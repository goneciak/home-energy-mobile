import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/app/gi_home_app.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/appliance/application/connection_ladder.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/appliance/data/host_resolver.dart';
import 'package:gi_home/src/features/diagnostics/application/diagnostics_providers.dart';
import 'package:gi_tools/mock_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../integration_test/support/homes_flow.dart';
import '../support/test_app.dart';

class MockSecureStorage extends Mock implements FlutterSecureStorage;

const _hostA = '192.168.1.20';
const _hostB = '192.168.1.30';

/// The device flows of `integration_test/homes_flow_test.dart` against
/// mock_core in process: the real app, session manager, storage keys and
/// router, with an older and a current GI Core.
void main() {
  final root = findRepoRoot(from: Directory.current);
  final fixtures = MockCoreFixtures.load(
    resolveFixturesDir(fixturesRoot(root), readBackendRef(root)),
  );

  late Map<String, String> secrets;
  late MockSecureStorage storage;
  late Directory reportRoot;
  late _MockCores transport;

  setUp(() {
    reportRoot = Directory.systemTemp.createTempSync('gi-flow-');
    addTearDown(() => reportRoot.deleteSync(recursive: true));
    secrets = {};
    storage = MockSecureStorage();
    when(() => storage.read(key: any(named: 'key')))
        .thenAnswer((i) async => secrets[i.namedArguments[#key]]);
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((i) async {
      secrets[i.namedArguments[#key] as String] =
          i.namedArguments[#value] as String;
    });
    when(() => storage.delete(key: any(named: 'key')))
        .thenAnswer((i) async => secrets.remove(i.namedArguments[#key]));
    when(storage.readAll).thenAnswer((_) async => {...secrets});
    transport = _MockCores({
      _hostA: MockCore(fixtures: fixtures, homes: MockCore.twoHomes(fixtures)),
      _hostB: MockCore(
        fixtures: fixtures,
        homes: MockCore.twoHomes(fixtures),
        setupOverrides: const {
          'deviceName': 'GI Home Domek',
          'initializedAt': '2026-03-01T08:00:00.000Z',
        },
      ),
    });
  });

  /// Starts the app, over the same storage when [prefs] is given again.
  Future<Future<void> Function()> start(WidgetTester tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('pl')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.view
      ..physicalSize = const Size(1200, 6400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final prefs = await tester.runAsync(inMemoryPreferences);
    Future<void> pump() async {
      await tester.pumpWidget(
        ProviderScope(
          retry: (retryCount, error) => null,
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs!),
            appInfoProvider.overrideWithValue(testAppInfo),
            coreHttpClientAdapterProvider.overrideWithValue(transport),
            secureStorageProvider.overrideWithValue(storage),
            reportDirectoryProvider.overrideWithValue(() async => reportRoot),
            hostResolverProvider.overrideWithValue(
              const StaticHostResolver({}),
            ),
          ],
          child: const GiHomeApp(),
        ),
      );
      await tester.pump();
    }

    await pump();
    return () async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      await pump();
    };
  }

  /// Polling timers end with the app.
  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 2));
  }

  Map<String, Object?> storedSession() => [
    for (final MapEntry(:key, :value) in secrets.entries)
      if (key.endsWith('/rt')) jsonDecode(value) as Map<String, Object?>,
  ].single;

  testWidgets('an older GI Core: connect, log in, no homes', (tester) async {
    await start(tester);

    await runOldCoreFlow(tester, transport.core(_hostA));

    expect(storedSession()['transport'], RefreshTransport.cookie.name);
    expect(
      transport.requests.where((r) => r.queryParameters.containsKey('homeId')),
      isEmpty,
    );
    await unmount(tester);
  });

  testWidgets('upgrade with a stored session, then homes and revocation', (
    tester,
  ) async {
    final restart = await start(tester);
    final core = transport.core(_hostA);
    var upgraded = false;

    await runUpgradeAndHomesFlow(
      tester,
      core,
      restart: () async {
        await restart();
        if (upgraded) return;
        upgraded = true;
        await tester.pump(const Duration(seconds: 1));
        // The next refresh (here forced; otherwise when the access token
        // expires) moves the stored cookie to the body in one request.
        final client = ProviderScope.containerOf(
          tester.element(find.byType(GiHomeApp)),
        ).read(giCoreClientProvider)!;
        unawaited(client.session.ensureFresh(force: true));
        await tester.pump(const Duration(seconds: 1));
        expect(storedSession()['transport'], RefreshTransport.body.name);
      },
    );

    expect(
      transport.requests.where((r) => r.path.endsWith('/auth/login')),
      hasLength(1),
    );
    await unmount(tester);
  });

  testWidgets('two instances keep their own sessions', (tester) async {
    await start(tester);

    await runInstancesFlow(
      tester,
      transport.core(_hostA),
      transport.core(_hostB),
    );

    expect(secrets.keys.where((key) => key.endsWith('/rt')), hasLength(2));
    expect(transport.mock(_hostA).activeSessions, 1);
    expect(transport.mock(_hostB).activeSessions, 1);
    await unmount(tester);
  });
}

/// One mock_core of the transport, as the flows steer it.
final class _FlowMock implements FlowCore {
  new(this.address, this.mock);

  @override
  final String address;
  final MockCore mock;

  @override
  Future<void> setLegacy({required bool legacy}) async =>
      mock.mode = legacy ? MockCoreMode.legacy : MockCoreMode.current;

  @override
  Future<void> setRole(String email, String homeId, String? role) async =>
      mock.setMembership(
        email,
        homeId,
        role == null ? null : HomeRole.values.byName(role),
      );

  @override
  Future<void> revokeSessions(String email) async => mock.revokeSessions(email);
}

/// The app's transport: each host is answered by its mock_core in process.
final class _MockCores implements HttpClientAdapter {
  new(this._mocks);

  final Map<String, MockCore> _mocks;
  final List<Uri> requests = [];

  MockCore mock(String host) => _mocks[host]!;

  _FlowMock core(String host) => _FlowMock('$host:3000', mock(host));

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options.uri);
    final mock = _mocks[options.uri.host];
    if (mock == null) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'Connection refused',
      );
    }
    final bytes = requestStream == null
        ? const <int>[]
        : await requestStream.fold<List<int>>(
            [],
            (all, chunk) => all..addAll(chunk),
          );
    final reply = await mock.answer(
      options.method,
      options.uri,
      headers: {
        for (final MapEntry(:key, :value) in options.headers.entries)
          if (value != null) key.toLowerCase(): '$value',
      },
      body: utf8.decode(bytes),
    );
    return ResponseBody.fromString(
      reply.body,
      reply.status,
      headers: reply.headers,
    );
  }

  @override
  void close({bool force = false}) {}
}
