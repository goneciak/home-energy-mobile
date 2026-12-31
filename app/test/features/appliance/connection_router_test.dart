import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/lifecycle/app_foreground.dart';
import 'package:gi_home/src/core/platform/network_change_source.dart';
import 'package:gi_home/src/features/appliance/application/connection_router.dart';
import 'package:gi_home/src/features/appliance/domain/appliance_profile.dart';
import 'package:gi_home/src/features/appliance/domain/instance_parts.dart';

import '../../support/fake_gi_cloud.dart';
import '../../support/test_app.dart';

final ApplianceProfile _profile = testProfile.linkedRemote(
  const RemoteLink(cloudOrigin: testConsole, applianceId: testApplianceId),
  testRemoteOrigin,
);

ProbeResult _answer(ApplianceAddress address, DateTime? initializedAt) =>
    ProbeResult(
      address: address,
      health: HealthLive.fromJson(const {
        'status': 'ok',
        'timestamp': '2026-11-17T22:06:20.184Z',
      }),
      setup: SetupStatus(
        initialized: initializedAt != null,
        initializedAt: initializedAt,
      ),
    );

/// What each way answers: a fingerprint, `null` for a reset appliance, or
/// nothing at all.
final class _World {
  DateTime? home = _profile.initializedAt;
  DateTime? relay = _profile.initializedAt;
  bool homeDown = false;
  bool relayDown = false;
  int homeProbes = 0;
  int relayProbes = 0;
  NetworkState? network;
}

void main() {
  late _World world;
  late AppForeground foreground;
  late DateTime now;
  var usable = 0;

  setUp(() {
    world = _World();
    foreground = AppForeground();
    now = DateTime.utc(2026, 12, 1, 12);
    usable = 0;
  });

  ConnectionRouter router() => ConnectionRouter(
    profile: () => _profile,
    probeHome: (address) async {
      world.homeProbes++;
      if (world.homeDown) throw const ApiFailure.unreachable();
      return _answer(address, world.home);
    },
    probeRelay: (address) async {
      world.relayProbes++;
      if (world.relayDown) {
        throw const ApiFailure.unreachable(
          reason: RemoteFailureReasons.signInRequired,
        );
      }
      return _answer(address, world.relay);
    },
    network: () async => world.network,
    foreground: foreground,
    now: () => now,
    onUsable: () => usable++,
  );

  test('the home network comes first; GI Cloud is not asked', () async {
    final route = await router().resolve();

    expect(route.kind, RouteKind.lan);
    expect('${route.address}', _profile.baseUrl);
    expect(world.relayProbes, 0);
  });

  test('on mobile data only the home address is not tried', () async {
    world.network = const NetworkState({NetworkKind.mobile});

    expect((await router().resolve()).kind, RouteKind.relay);
    expect(world.homeProbes, 0);
  });

  test('on "mobile data only" the home address is tried when GI Cloud '
      'fails', () async {
    world
      ..network = const NetworkState({NetworkKind.mobile})
      ..relayDown = true;

    expect((await router().resolve()).kind, RouteKind.lan);
    expect(world.relayProbes, 1);
    expect(world.homeProbes, 1);
  });

  test('a return to the foreground looks again, home first', () async {
    world.homeDown = true;
    final subject = router();
    await subject.resolve();

    foreground.value = false;
    world.homeDown = false;
    foreground.value = true;

    expect((await subject.resolve()).kind, RouteKind.lan);
    subject.dispose();
  });

  for (final (name, fingerprint) in [
    ('another appliance', DateTime.utc(2025)),
    ('a reset one', null),
  ]) {
    test('$name on the home address only means "not here"', () async {
      world.home = fingerprint;

      expect((await router().resolve()).kind, RouteKind.relay);
    });
  }

  test('through GI Cloud a reset or another appliance is reported', () async {
    world
      ..homeDown = true
      ..relay = null;
    await expectLater(
      router().resolve(),
      throwsA(isA<ApplianceResetFailure>()),
    );
    world.relay = DateTime.utc(2025);
    await expectLater(
      router().resolve(),
      throwsA(isA<DifferentApplianceFailure>()),
    );
  });

  test('one selection serves concurrent requests, and a verified home '
      'address is trusted for 60 s', () async {
    final subject = router();

    await Future.wait([subject.resolve(), subject.resolve()]);
    now = now.add(const Duration(seconds: 59));
    await subject.resolve();
    expect(world.homeProbes, 1);

    now = now.add(const Duration(seconds: 2));
    await subject.resolve();
    expect(world.homeProbes, 2);
  });

  test('"neither answers" is repeated for 5 s without another try', () async {
    world
      ..homeDown = true
      ..relayDown = true;
    final subject = router();

    await expectLater(subject.resolve(), throwsA(isA<UnreachableFailure>()));
    await expectLater(subject.resolve(), throwsA(isA<UnreachableFailure>()));
    expect(world.relayProbes, 1);

    now = now.add(const Duration(seconds: 6));
    world.homeDown = false;
    expect((await subject.resolve()).kind, RouteKind.lan);
    expect(usable, 1);
  });

  test('a selection overtaken by a change of network is discarded', () async {
    final subject = router();

    final first = subject.resolve();
    world.homeDown = true;
    subject.invalidate();

    expect((await first).kind, RouteKind.relay);
    expect(subject.state, isA<RouteRelay>());
  });

  test('a late failure of an earlier route changes nothing', () async {
    final subject = router();
    final old = await subject.resolve();
    subject.invalidate();
    await subject.resolve();

    subject.reportFailure(old);

    expect(subject.state, isA<RouteHome>());
  });

  test('on GI Cloud the home network is tried again every minute', () {
    fakeAsync((async) {
      world.homeDown = true;
      final subject = router();
      unawaited(subject.resolve());
      async.flushMicrotasks();
      expect(subject.state, isA<RouteRelay>());

      async.elapse(const Duration(seconds: 61));
      expect(subject.state, isA<RouteRelay>());
      world.homeDown = false;
      async.elapse(const Duration(seconds: 61));

      expect(subject.state, isA<RouteHome>());
      expect(usable, 1);
      subject.dispose();
    });
  });
}
