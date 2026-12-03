import 'dart:async';

import 'package:gi_core_api/gi_core_api.dart';
import 'package:test/test.dart';

import 'support/fake_core.dart' show FakeClock;
import 'support/fake_gateway.dart';

void main() {
  late DateTime now;
  late FakeClock clock;
  late FakeGateway gateway;
  late InMemoryCloudTokenStore store;
  late RemoteAccessSession session;

  setUp(() {
    now = DateTime.utc(2026, 12, 3, 12);
    clock = FakeClock();
    gateway = FakeGateway(now: () => now);
    store = InMemoryCloudTokenStore(
      CloudToken.fromJwt(fakeJwt(now.add(const Duration(hours: 24)))),
    );
    session = RemoteAccessSession(
      cloud: GiCloudClient(origin: consoleOrigin, httpClientAdapter: gateway),
      applianceId: applianceId,
      store: store,
      clock: clock,
      now: () => now,
    );
  });

  test('concurrent callers share one attempt, which pins the origin', () async {
    final values = await Future.wait([
      session.ensureSession(),
      session.ensureSession(),
      session.ensureSession(),
    ]);

    expect(values.toSet(), {'rat-1'});
    expect(gateway.minted, 1);
    expect(session.origin, remoteOrigin);
  });

  test('renews after 25 minutes on the monotonic clock', () async {
    await session.ensureSession();
    clock.advance(const Duration(minutes: 24));
    expect(await session.ensureSession(), 'rat-1');
    clock.advance(const Duration(minutes: 1));
    expect(await session.ensureSession(), 'rat-2');
  });

  test('renews after 25 minutes on the wall clock (the phone slept)', () async {
    await session.ensureSession();
    now = now.add(const Duration(minutes: 26));
    expect(await session.ensureSession(), 'rat-2');
  });

  test('an expired cloud token sends nothing and is removed', () async {
    now = now.add(const Duration(hours: 25));

    await expectLater(session.ensureSession(), throwsA(isA<CloudFailure>()));

    expect(gateway.requests, isEmpty);
    expect(store.token, isNull);
    expect(session.state, RemoteAccessState.signInRequired);
  });

  test('the cookie does not outlive the cloud token', () async {
    store.token = CloudToken.fromJwt(
      fakeJwt(now.add(const Duration(minutes: 5))),
    );
    await session.ensureSession();
    now = now.add(const Duration(minutes: 6));

    await expectLater(session.ensureSession(), throwsA(isA<CloudFailure>()));
    expect(session.state, RemoteAccessState.signInRequired);
  });

  test('401 clears the token; a new sign-in recovers', () async {
    final states = <RemoteAccessState>[];
    session.states.listen(states.add);
    gateway.routes['/api/v1/appliances/$applianceId/remote-session'] = (_) =>
        jsonAnswer({'statusCode': 401}, 401);
    await expectLater(session.ensureSession(), throwsA(isA<CloudFailure>()));
    expect(store.token, isNull);

    gateway.routes.clear();
    await session.signIn(
      CloudToken.fromJwt(fakeJwt(now.add(const Duration(hours: 24)))),
    );
    await session.ensureSession();
    await pumpEventQueue();

    expect(states, [RemoteAccessState.signInRequired, RemoteAccessState.ready]);
  });

  test('403 is accessDenied and keeps the token', () async {
    gateway.routes['/api/v1/appliances/$applianceId/remote-session'] = (_) =>
        jsonAnswer({'statusCode': 403, 'message': 'NOT_AUTHORIZED'}, 403);
    await expectLater(session.ensureSession(), throwsA(isA<CloudFailure>()));
    expect(session.state, RemoteAccessState.accessDenied);
    expect(store.token, isNotNull);
  });

  test('a pinned origin is never replaced', () async {
    await session.ensureSession();
    gateway.remoteUrl = 'https://$applianceId.other.gi.test/?rat=t';
    clock.advance(const Duration(minutes: 30));

    await expectLater(session.ensureSession(), throwsA(isA<CloudFailure>()));
    expect(
      gateway.requests.where((r) => r.uri.host.contains('other')),
      isEmpty,
    );
  });

  test('checkSignIn reports a missing token without sending', () async {
    store.token = null;
    await session.checkSignIn();
    expect(session.state, RemoteAccessState.signInRequired);
    expect(gateway.requests, isEmpty);
  });

  test('signOut forgets everything', () async {
    await session.ensureSession();
    await session.signOut();
    expect(store.token, isNull);
    await expectLater(session.ensureSession(), throwsA(isA<CloudFailure>()));
  });
}
