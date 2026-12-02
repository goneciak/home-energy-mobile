import 'dart:async';
import 'dart:convert';

import 'package:gi_core_api/gi_core_api.dart';
import 'package:test/test.dart';

import 'support/fake_core.dart';

/// Mobile session mode (ADR 0020): the refresh token in the response body,
/// the cookie flow of an older GI Core, and moving between the two.
void main() {
  late FakeCore core;
  late FakeClock clock;
  late RecordingVault vault;
  late GiCoreClient client;
  final now = DateTime.utc(2026, 11, 17, 12);

  // Body tokens: `<session id>.<secret>`, like the cookie values.
  final body1 = testCookieValue1;
  final body2 = testCookieValue2;
  final body3 = testCookieValue3;

  Map<String, Object?> mobileRefresh(
    String access,
    String refresh, {
    int? refreshExpiresIn = 1000,
  }) => {
    ...refreshBody(access),
    'refreshToken': refresh,
    'refreshExpiresIn': ?refreshExpiresIn,
  };

  void serveMobileLogin() => core.on(
    'POST',
    '/auth/login',
    (_) => FakeResponse.json({
      ...loginBody(),
      'refreshToken': body1,
      'refreshExpiresIn': 2592000,
    }),
  );

  void serveCookieLogin() => core.on(
    'POST',
    '/auth/login',
    (_) => FakeResponse.json(
      loginBody(),
      headers: {
        'set-cookie': [setCookieFor(testCookieValue1)],
      },
    ),
  );

  Future<void> login() => client.login(email: 'a@b.c', password: 'pw');

  void useVault(RecordingVault next) {
    vault = next;
    client = testClient(core, vault: vault, clock: clock);
  }

  List<FakeRequest> refreshes() => core.requestsTo('POST', '/auth/refresh');

  setUp(() {
    core = FakeCore();
    clock = FakeClock();
    useVault(RecordingVault(core.events));
    core
      ..on('GET', '/health/live', (_) => FakeResponse.json({'status': 'ok'}))
      ..on(
        'GET',
        '/auth/me',
        (_) =>
            FakeResponse.json(fixtureObject('AuthController_getMe/owner.json')),
      );
  });

  tearDown(() => client.close());

  group('login', () {
    test('asks for mobile mode and stores the body token', () async {
      serveMobileLogin();

      await login();

      final request = core.requestsTo('POST', '/auth/login').single;
      expect(request.header('x-gi-client'), 'mobile');
      expect(request.json!.keys, unorderedEquals(['email', 'password']));
      final stored = vault.credential!;
      expect(stored.transport, RefreshTransport.body);
      expect(stored.value, body1);
      expect(stored.absoluteExpiry, now.add(const Duration(seconds: 2592000)));
      expect(client.session.sessionExpiresAt, stored.absoluteExpiry);
    });

    test('an older Core answers with the cookie', () async {
      serveCookieLogin();

      await login();

      expect(vault.credential!.transport, RefreshTransport.cookie);
      expect(vault.credential!.value, testCookieValue1);
    });

    test('the body token wins over a cookie', () async {
      core.on(
        'POST',
        '/auth/login',
        (_) => FakeResponse.json(
          {...loginBody(), 'refreshToken': body2, 'refreshExpiresIn': 60},
          headers: {
            'set-cookie': [setCookieFor(testCookieValue1)],
          },
        ),
      );

      await login();

      expect(vault.credential!.value, body2);
      expect(vault.credential!.transport, RefreshTransport.body);
    });

    test('a body token unusable in a header is not stored', () async {
      core.on(
        'POST',
        '/auth/login',
        (_) => FakeResponse.json({
          ...loginBody(),
          'refreshToken': 'a b;c',
          'refreshExpiresIn': 60,
        }),
      );

      await expectLater(login(), throwsA(isA<RefreshCookieMissingFailure>()));
      expect(vault.credential, isNull);
    });

    test('neither the log nor toString shows a refresh token', () async {
      final lines = <String>[];
      await client.close();
      client = testClient(core, vault: vault, clock: clock, log: lines.add);
      serveMobileLogin();
      core.on(
        'POST',
        '/auth/refresh',
        (_) => FakeResponse.json(mobileRefresh('access-2', body2)),
      );

      await login();
      await client.session.ensureFresh(force: true);

      final printed = [
        ...lines,
        '${vault.credential}',
        LoginResponse.fromJson({...loginBody(), 'refreshToken': body1})
            .toString(),
        RefreshResponse.fromJson(mobileRefresh('access-2', body2)).toString(),
      ].join('\n');
      expect(printed, isNot(contains(body1)));
      expect(printed, isNot(contains(body2)));
    });
  });

  group('refresh', () {
    test(
      'sends the token as cookie and body, and rotates the body one',
      () async {
        serveMobileLogin();
        await login();
        final values = [body2, body3];
        core.on('POST', '/auth/refresh', (_) {
          final value = values.removeAt(0);
          return FakeResponse.json(mobileRefresh('access-x', value));
        });

        await client.session.ensureFresh(force: true);
        await client.session.ensureFresh(force: true);

        expect(
          [for (final r in refreshes()) r.header('x-gi-client')],
          ['mobile', 'mobile'],
        );
        expect(
          [for (final r in refreshes()) r.json],
          [
            {'refreshToken': body1},
            {'refreshToken': body2},
          ],
        );
        expect(
          [for (final r in refreshes()) r.header('cookie')],
          ['gi_refresh_token=$body1', 'gi_refresh_token=$body2'],
        );
        expect(refreshes().first.header('authorization'), isNull);
        expect(vault.credential!.value, body3);
        expect(vault.credential!.generation, 2);
        expect(
          vault.credential!.absoluteExpiry,
          now.add(const Duration(seconds: 1000)),
        );
      },
    );

    test('without refreshExpiresIn the session end is kept', () async {
      serveMobileLogin();
      await login();
      final end = vault.credential!.absoluteExpiry;
      core.on(
        'POST',
        '/auth/refresh',
        (_) => FakeResponse.json(
          mobileRefresh('access-2', body2, refreshExpiresIn: null),
        ),
      );

      await client.session.ensureFresh(force: true);

      expect(vault.credential!.absoluteExpiry, end);
    });

    test('a stored cookie session moves to the body token without a '
        'login', () async {
      // A record written before mobile mode has no `transport`.
      final legacy = storedCookie().toJson()..remove('transport');
      await client.close();
      useVault(
        RecordingVault(
          core.events,
          RefreshCredential.fromJson(
            jsonDecode(jsonEncode(legacy)) as Map<String, dynamic>,
          ),
        ),
      );
      expect(vault.credential!.transport, RefreshTransport.cookie);
      core.on(
        'POST',
        '/auth/refresh',
        (_) => FakeResponse.json(mobileRefresh('access-2', body2)),
      );

      expect(await client.session.restore(), isA<AuthAuthenticated>());

      expect(refreshes().single.json, {'refreshToken': body1});
      expect(refreshes().single.header('cookie'), 'gi_refresh_token=$body1');
      expect(vault.credential!.transport, RefreshTransport.body);
      expect(vault.credential!.value, body2);
      expect(core.requestsTo('POST', '/auth/login'), isEmpty);
    });

    test('a Core downgrade moves a body session back to the cookie', () async {
      serveMobileLogin();
      await login();
      core.on(
        'POST',
        '/auth/refresh',
        (_) => FakeResponse.json(
          refreshBody('access-2'),
          headers: {
            'set-cookie': [setCookieFor(testCookieValue2)],
          },
        ),
      );

      await client.session.ensureFresh(force: true);

      expect(
        refreshes().single.header('cookie'),
        'gi_refresh_token=$testCookieValue1',
      );
      expect(vault.credential!.transport, RefreshTransport.cookie);
      expect(vault.credential!.value, testCookieValue2);
    });

    test('no token in the answer ends the session, never resending', () async {
      serveMobileLogin();
      await login();
      core.on(
        'POST',
        '/auth/refresh',
        (_) => FakeResponse.json(refreshBody('access-2')),
      );

      await expectLater(
        client.session.ensureFresh(force: true),
        throwsA(
          const ApiFailure.sessionLost(reason: SessionLostReason.protocol),
        ),
      );
      await expectLater(
        client.session.accessToken(),
        throwsA(isA<SessionLostFailure>()),
      );

      expect(refreshes(), hasLength(1));
      expect(vault.credential, isNull);
    });

    for (final (status, code, reason) in [
      (401, 'AUTH_REFRESH_TOKEN_REUSED', SessionLostReason.refreshTokenReused),
      (
        401,
        'AUTH_REFRESH_TOKEN_INVALID',
        SessionLostReason.refreshTokenInvalid,
      ),
      (401, 'AUTH_SESSION_REVOKED', SessionLostReason.sessionRevoked),
      (403, 'USER_DISABLED', SessionLostReason.userDisabled),
    ]) {
      test('$code ends the body session', () async {
        serveMobileLogin();
        await login();
        core.on(
          'POST',
          '/auth/refresh',
          (_) => FakeResponse.error(status, code),
        );

        await expectLater(
          client.session.ensureFresh(force: true),
          throwsA(ApiFailure.sessionLost(reason: reason)),
        );

        expect(client.session.state, AuthState.sessionLost(reason));
        expect(vault.credential, isNull);
        expect(vault.accessToken, isNull);
        expect(refreshes(), hasLength(1));
      });
    }

    test('an expired session is not sent', () async {
      await client.close();
      useVault(
        RecordingVault(
          core.events,
          storedCookie(absoluteExpiry: now.subtract(const Duration(seconds: 1)))
              .copyWith(transport: RefreshTransport.body),
        ),
      );

      expect(
        await client.session.restore(),
        const AuthState.sessionLost(SessionLostReason.expired),
      );
      expect(core.requests, isEmpty);
    });

    test('many concurrent 401s share one refresh', () async {
      serveMobileLogin();
      await login();
      core
        ..on('POST', '/auth/refresh', (_) async {
          await Future<void>.delayed(const Duration(milliseconds: 10));
          return FakeResponse.json(mobileRefresh('access-2', body2));
        })
        ..on(
          'GET',
          '/devices',
          (request) => request.header('authorization') == 'Bearer access-2'
              ? FakeResponse.json(
                  fixtureJson('DevicesController_list/seeded.json'),
                )
              : FakeResponse.error(401, 'AUTH_ACCESS_TOKEN_EXPIRED'),
        );

      await Future.wait([for (var i = 0; i < 12; i++) client.devices()]);

      expect(refreshes(), hasLength(1));
    });

    for (final (name, lost) in <(String, FakeHandler)>[
      ('a timeout', (request) => throw receiveTimeout(request)),
      ('a 200 that is not JSON', (_) => FakeResponse.html('<html></html>')),
    ]) {
      test('$name is ambiguous: a health check comes first and a following '
          'REUSED ends the session', () async {
        serveMobileLogin();
        await login();
        core.on('POST', '/auth/refresh', lost);

        await expectLater(
          client.session.ensureFresh(force: true),
          throwsA(isA<ApiFailure>()),
        );
        expect(client.session.isRefreshAmbiguous, isTrue);
        expect(vault.credential!.value, body1);
        expect(refreshes(), hasLength(1));

        core.on(
          'POST',
          '/auth/refresh',
          (_) => FakeResponse.error(401, 'AUTH_REFRESH_TOKEN_REUSED'),
        );
        final before = core.requests.length;
        await expectLater(
          client.session.ensureFresh(force: true),
          throwsA(
            const ApiFailure.sessionLost(
              reason: SessionLostReason.refreshTokenReused,
            ),
          ),
        );

        expect(
          [for (final r in core.requests.skip(before)) r.path],
          ['/api/v1/health/live', '/api/v1/auth/refresh'],
        );
        expect(vault.credential, isNull);
      });
    }

    test('a failed vault write removes the stale token and the session goes '
        'on from memory', () async {
      await client.close();
      final failing = _FailingWrites(core.events);
      useVault(failing);
      serveMobileLogin();
      await login();
      failing.failWrites = true;
      final values = [body2, body3];
      core.on(
        'POST',
        '/auth/refresh',
        (_) => FakeResponse.json(mobileRefresh('access-2', values.removeAt(0))),
      );

      await client.session.ensureFresh(force: true);
      expect(vault.credential, isNull);
      await client.session.ensureFresh(force: true);

      expect(refreshes().last.json, {'refreshToken': body2});
    });

    test('offline keeps the token', () async {
      serveMobileLogin();
      await login();
      core.on('POST', '/auth/refresh', (request) => throw refused(request));

      await expectLater(
        client.session.ensureFresh(force: true),
        throwsA(isA<UnreachableFailure>()),
      );

      expect(vault.credential!.value, body1);
      expect(client.session.state, isA<AuthAuthenticated>());
      expect(client.session.isRefreshAmbiguous, isFalse);
    });

    test('logout offline still wipes the phone', () async {
      serveMobileLogin();
      await login();
      core.on('POST', '/auth/logout', (request) => throw refused(request));

      final result = await client.logout();

      expect(result.serverSessionEnded, isFalse);
      expect(vault.credential, isNull);
      expect(client.session.state, const AuthState.unauthenticated());
    });
  });

  group('a write refused with an expired token', () {
    setUp(() async {
      serveMobileLogin();
      await login();
      core.on(
        'POST',
        '/auth/refresh',
        (_) => FakeResponse.json(mobileRefresh('access-2', body2)),
      );
    });

    test('is sent once; the session is refreshed', () async {
      core.on(
        'POST',
        '/auth/logout-all',
        (_) => FakeResponse.error(401, 'AUTH_ACCESS_TOKEN_EXPIRED'),
      );

      await expectLater(
        client.logoutAll(),
        throwsA(
          isA<UnauthorizedFailure>()
              .having(
                (f) => f.code,
                'code',
                GiErrorCodes.sessionRenewedActionNotRepeated,
              )
              .having((f) => f.requestId, 'requestId', 'srv-req-err'),
        ),
      );

      expect(core.requestsTo('POST', '/auth/logout-all'), hasLength(1));
      expect(refreshes(), hasLength(1));
      expect(vault.credential!.value, body2);
      expect(client.session.state, isA<AuthAuthenticated>());
    });

    test('reports the lost session when the refresh fails for good', () async {
      core
        ..on(
          'POST',
          '/auth/refresh',
          (_) => FakeResponse.error(401, 'AUTH_SESSION_REVOKED'),
        )
        ..on(
          'POST',
          '/auth/logout-all',
          (_) => FakeResponse.error(401, 'AUTH_ACCESS_TOKEN_EXPIRED'),
        );

      await expectLater(
        client.logoutAll(),
        throwsA(
          const ApiFailure.sessionLost(
            reason: SessionLostReason.sessionRevoked,
          ),
        ),
      );
      expect(core.requestsTo('POST', '/auth/logout-all'), hasLength(1));
    });

    test('a 401 that is not about the token is reported as it is', () async {
      core.on(
        'POST',
        '/users/me/change-password',
        (_) => FakeResponse.error(401, 'AUTH_INVALID_CREDENTIALS'),
      );

      await expectLater(
        client.changePassword(
          const ChangePasswordRequest(
            currentPassword: 'Old12345',
            newPassword: 'New12345',
          ),
        ),
        throwsA(
          isA<UnauthorizedFailure>().having(
            (f) => f.code,
            'code',
            'AUTH_INVALID_CREDENTIALS',
          ),
        ),
      );
      expect(
        core.requestsTo('POST', '/users/me/change-password'),
        hasLength(1),
      );
    });
  });
}

/// A vault whose writes fail once [failWrites] is set; clearing still works.
final class _FailingWrites extends RecordingVault {
  new(super.events);

  bool failWrites = false;

  @override
  Future<void> write(RefreshCredential credential) {
    if (failWrites) throw Exception('store unavailable');
    return super.write(credential);
  }
}
