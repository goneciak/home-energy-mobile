import 'dart:async';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/lifecycle/app_foreground.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/devices/application/device_snapshot.dart';
import 'package:gi_home/src/features/devices/data/device_snapshot_store.dart';
import 'package:gi_home/src/features/homes/application/home_access_doubts.dart';
import 'package:gi_home/src/features/homes/application/home_context_notifier.dart';
import 'package:gi_home/src/features/homes/application/home_store_provider.dart';
import 'package:gi_home/src/features/homes/domain/home_context.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/automation_fixtures.dart';
import '../../support/fake_core_adapter.dart';
import '../../support/test_app.dart';

Map<String, Object?> _home(String id, [String role = 'OWNER']) => {
  'id': id,
  'name': id,
  'role': role,
};

void main() {
  late List<Map<String, Object?>> homes;

  /// The status of `GET /homes`; 200 answers [homes].
  late int status;
  Completer<void>? hold;
  late FakeCoreAdapter adapter;
  late GiCoreClient client;
  late AppForeground foreground;
  late SharedPreferencesWithCache prefs;
  late DateTime now;
  late List<Duration> backoff;
  Completer<void>? holdPurge;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    prefs = await inMemoryPreferences(profile: testProfile);
    homes = [_home('a')];
    status = 200;
    hold = null;
    now = DateTime.utc(2026, 11, 20);
    backoff = const [Duration(minutes: 1)];
    holdPurge = null;
    foreground = AppForeground();
    addTearDown(foreground.dispose);
    adapter = FakeCoreAdapter({
      'POST /api/v1/auth/login': (_) => jsonReply(
        {'accessToken': 'access', 'expiresIn': 900, 'user': ownerUser},
        headers: {
          'set-cookie': [testSetCookie],
        },
      ),
      'GET /api/v1/homes': (_) async {
        // The answer is what the server knew when it was asked.
        final answer = [...homes];
        final code = status;
        await hold?.future;
        return code == 200
            ? jsonReply(answer)
            : jsonReply(errorEnvelope(code, 'HTTP_$code'), status: code);
      },
      'POST /api/v1/rooms': (_) =>
          jsonReply(errorEnvelope(403, 'HOME_FORBIDDEN'), status: 403),
    });
    client = GiCoreClient.create(
      address: ApplianceAddress.parse('http://gi-home.local'),
      vault: InMemoryTokenVault(),
      clientInfo: const ClientInfo(appVersion: '0.1.0', platform: 'test'),
      httpClientAdapter: adapter,
      retryBackoff: (_) => Duration.zero,
    );
    await client.login(email: 'a@gihome.test', password: 'Secret123');
    adapter.requests.clear();
    addTearDown(client.close);
  });

  /// Lets every pending event run and, with [c], waits for the running read.
  /// Never a fixed wall-clock wait: that fails on a loaded machine.
  Future<void> settle([ProviderContainer? c]) async {
    await pumpEventQueue();
    if (c == null) return;
    await c.read(homeContextProvider.notifier).idle;
    await pumpEventQueue();
  }

  /// Waits for what a retry timer brings.
  Future<void> until(bool Function() met) async {
    final watch = Stopwatch()..start();
    while (!met()) {
      if (watch.elapsed > const Duration(seconds: 10)) fail('never happened');
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  int asked() => adapter.requestedRoutes
      .where((route) => route == 'GET /api/v1/homes')
      .length;

  ProviderContainer container() {
    final c = ProviderContainer(
      retry: (retryCount, error) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        giCoreClientProvider.overrideWithValue(client),
        currentUserProvider.overrideWithValue(
          automationTestUser(UserRole.admin),
        ),
        appForegroundProvider.overrideWithValue(foreground),
        clockProvider.overrideWithValue(() => now),
        homesRetryBackoffProvider.overrideWith((ref) => backoff),
        deviceSnapshotStoreProvider.overrideWithValue(
          _HeldStore(() => holdPurge?.future),
        ),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  Future<ProviderContainer> start() async {
    final c = container()..listen(homeContextProvider, (_, _) {});
    await settle(c);
    return c;
  }

  HomeContext read(ProviderContainer c) => c.read(homeContextProvider);
  HomeContextNotifier notifier(ProviderContainer c) =>
      c.read(homeContextProvider.notifier);

  group('discovery', () {
    test('loading first, then the only home is selected', () async {
      final c = container();
      expect(read(c), const HomeContext.loading());
      await settle(c);
      expect(read(c).activeHome?.id, 'a');
      expect(asked(), 1);
    });

    test('no home', () async {
      homes = [];
      expect(read(await start()), const HomeContext.noHome());
    });

    test('several homes need a choice, which is remembered', () async {
      homes = [_home('a'), _home('b', 'VIEWER')];
      final first = await start();
      expect(read(first), isA<HomesNeedSelection>());

      await notifier(first).select('b');
      expect(read(first).activeHome?.id, 'b');
      await notifier(first).select('unknown');
      expect(read(first).activeHome?.id, 'b');

      expect(read(await start()).activeHome?.id, 'b');
    });

    test('a remembered home that disappeared is dropped', () async {
      homes = [_home('a'), _home('b')];
      final c = await start();
      await notifier(c).select('b');

      homes = [_home('a'), _home('c')];
      await notifier(c).refresh();

      expect(read(c), isA<HomesNeedSelection>());
      expect(
        c
            .read(homeStoreProvider)
            .read(profileId: testProfile.profileId, userId: 'u1')
            .homeId,
        isNull,
      );
    });

    test('an older Core is unsupported, at once the next time', () async {
      status = 404;
      expect(read(await start()), const HomeContext.unsupported());

      status = 500;
      final again = container();
      expect(read(again), const HomeContext.unsupported());
      await settle(again);
      expect(read(again), const HomeContext.unsupported());
    });

    test('a remembered older Core that was not confirmed is asked again until '
        'it answers', () async {
      status = 404;
      await start();

      backoff = const [Duration(milliseconds: 30)];
      status = 500;
      final c = await start();
      expect(read(c), const HomeContext.unsupported());
      adapter.requests.clear();
      await until(() => asked() > 0);
      expect(read(c), const HomeContext.unsupported());

      status = 200;
      await until(() => read(c) is HomesActive);
      await settle(c);
      final done = asked();
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(asked(), done);
    });

    test('a confirmed older Core is not asked again on its own', () async {
      backoff = const [Duration(milliseconds: 30)];
      status = 404;
      await start();
      adapter.requests.clear();
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(asked(), 0);
    });

    test('a failure proves nothing', () async {
      status = 500;
      final state = read(await start()) as HomesUnavailable;
      expect(state.knownSupport, HomeSupport.unknown);
      expect(state.failure, isNotNull);
    });

    test('offline keeps the choice and the cached homes', () async {
      await start();
      status = 500;
      final state = read(await start()) as HomesUnavailable;
      expect(state.knownSupport, HomeSupport.supported);
      expect(state.rememberedHomeId, 'a');
      expect(state.cachedHomes.single.id, 'a');
    });
  });

  group('during a session', () {
    test('one request at a time', () async {
      final c = await start();
      adapter.requests.clear();
      hold = Completer<void>();
      final both = [notifier(c).refresh(), notifier(c).refresh()];
      await until(() => asked() == 1);
      await settle();
      hold!.complete();
      await Future.wait(both);
      expect(asked(), 1);
    });

    test('resume reads again and a downgrade applies at once', () async {
      final c = await start();
      homes = [_home('a', 'VIEWER')];
      foreground
        ..update(AppLifecycleState.paused)
        ..update(AppLifecycleState.resumed);
      await settle(c);
      expect(read(c).activeHome?.role, HomeRole.viewer);
    });

    test('a removed home applies at once', () async {
      final c = await start();
      homes = [];
      await notifier(c).refresh();
      expect(read(c), const HomeContext.noHome());
    });

    test('a failed refresh keeps the confirmed homes', () async {
      final c = await start();
      status = 500;
      await notifier(c).refresh();
      expect(read(c).activeHome?.id, 'a');
    });

    test('a failed read after a refusal confirms nothing', () async {
      final c = await start();
      status = 500;
      c
          .read(homeAccessDoubtsProvider.notifier)
          .report(const ApiFailure.forbidden(code: 'HTTP_403'));
      await settle(c);
      expect(read(c), isA<HomesUnavailable>());
    });

    test('the same refusal asks at most once per cooldown', () async {
      final c = await start();
      adapter.requests.clear();
      void refuse() => c
          .read(homeAccessDoubtsProvider.notifier)
          .report(const ApiFailure.notFound(code: 'DEVICE_NOT_FOUND'));
      for (var i = 0; i < 4; i++) {
        refuse();
        await settle(c);
      }
      expect(asked(), 1);
      now = now.add(HomeContextNotifier.doubtCooldown);
      refuse();
      await settle(c);
      expect(asked(), 2);
    });

    test('other failures ask nothing', () async {
      final c = await start();
      adapter.requests.clear();
      c.read(homeAccessDoubtsProvider.notifier)
        ..report(const ApiFailure.notFound(code: 'ROOM_NOT_FOUND'))
        ..report(StateError('x'));
      await settle(c);
      expect(asked(), 0);
    });

    test('a refusal during a request asks once more after it', () async {
      final c = await start();
      adapter.requests.clear();
      hold = Completer<void>();
      final running = notifier(c).refresh();
      await until(() => asked() == 1);
      homes = [_home('a', 'VIEWER')];
      c
          .read(homeAccessDoubtsProvider.notifier)
          .report(const ApiFailure.forbidden(code: 'HTTP_403'));
      await settle();
      hold!.complete();
      await running;
      expect(asked(), 2);
      expect(read(c).activeHome?.role, HomeRole.viewer);
    });

    test('HOME_FORBIDDEN of the client reads the homes again', () async {
      final c = await start();
      adapter.requests.clear();
      homes = [_home('a', 'VIEWER')];
      await expectLater(
        client.createRoom('Garaż', homeId: 'a'),
        throwsA(isA<ForbiddenFailure>()),
      );
      await settle(c);
      expect(asked(), 1);
      expect(read(c).activeHome?.role, HomeRole.viewer);
    });

    test('a refusal during a request holds when the next one fails', () async {
      final c = await start();
      adapter.requests.clear();
      hold = Completer<void>();
      final running = notifier(c).refresh();
      await until(() => asked() == 1);
      status = 500;
      c
          .read(homeAccessDoubtsProvider.notifier)
          .report(const ApiFailure.forbidden(code: 'HTTP_403'));
      await settle();
      hold!.complete();
      await running;
      expect(asked(), 2);
      expect(read(c), isA<HomesUnavailable>());
    });

    test('a selection made while a read ends stays remembered', () async {
      homes = [_home('a'), _home('b')];
      final c = await start();
      await notifier(c).select('a');

      holdPurge = Completer<void>();
      final running = notifier(c).refresh();
      await settle();
      await notifier(c).select('b');
      holdPurge!.complete();
      await running;
      await notifier(c).refresh();

      expect(read(c).activeHome?.id, 'b');
    });

    test('an empty list checks the access once per cooldown and keeps the '
        'homes on failure', () async {
      final c = await start();
      adapter.requests.clear();
      status = 500;
      notifier(c).verifyAccess();
      await settle(c);
      notifier(c).verifyAccess();
      await settle(c);
      expect(asked(), 1);
      expect(read(c).activeHome?.id, 'a');

      status = 200;
      homes = [];
      now = now.add(HomeContextNotifier.doubtCooldown);
      notifier(c).verifyAccess();
      await settle(c);
      expect(read(c), const HomeContext.noHome());
    });

    for (final (answer, expected) in [
      (200, isA<HomesActive>()),
      (404, isA<HomesUnsupported>()),
    ]) {
      test('a first read that failed is repeated until it answers $answer, '
          'without the user', () async {
        backoff = const [Duration(milliseconds: 30)];
        status = 500;
        final c = await start();
        expect(read(c), isA<HomesUnavailable>());
        await until(() => asked() > 1);

        status = answer;
        await until(() => expected.matches(read(c), {}));
        await settle(c);
        final done = asked();
        await Future<void>.delayed(const Duration(milliseconds: 80));
        expect(asked(), done);
      });
    }

    test('nothing is repeated in the background', () async {
      backoff = const [Duration(milliseconds: 30)];
      status = 500;
      final c = await start();
      foreground.update(AppLifecycleState.paused);
      await settle(c);
      final before = asked();
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(asked(), before);
    });

    test('on an older Core a refusal asks nothing', () async {
      status = 404;
      final c = await start();
      adapter.requests.clear();
      c
          .read(homeAccessDoubtsProvider.notifier)
          .report(const ApiFailure.forbidden(code: 'HTTP_403'));
      await settle(c);
      expect(asked(), 0);
    });
  });
}

class _HeldStore extends Fake implements DeviceSnapshotStore {
  new(this.held);

  final Future<void>? Function() held;

  @override
  Future<void> retainHomes({
    required String profileId,
    required String userId,
    required Set<String> homes,
  }) async => await held();
}
