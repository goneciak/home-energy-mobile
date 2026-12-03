import 'dart:convert';

import 'package:gi_core_api/gi_core_api.dart';
import 'package:test/test.dart';

import 'support/fake_gateway.dart';

void main() {
  final now = DateTime.utc(2026, 12, 3, 12);
  late FakeGateway gateway;
  late GiCloudClient cloud;
  late CloudToken token;

  setUp(() {
    gateway = FakeGateway(now: () => now);
    cloud = GiCloudClient(origin: consoleOrigin, httpClientAdapter: gateway);
    token = CloudToken.fromJwt(fakeJwt(now.add(const Duration(hours: 24))));
  });

  Matcher fails(CloudFailureKind kind) =>
      throwsA(isA<CloudFailure>().having((f) => f.kind, 'kind', kind));

  group('console address', () {
    test('defaults to https and drops the path', () {
      expect(
        parseCloudOrigin(' Console.GI.test/login?x=1 ').toString(),
        'https://console.gi.test',
      );
    });

    for (final bad in ['', 'http://console.gi.test', 'https://u:p@x.test']) {
      test('refuses "$bad"', () {
        expect(() => parseCloudOrigin(bad), throwsFormatException);
      });
    }
  });

  test('login: 201 gives a token with the expiry of the JWT', () async {
    final result = await cloud.login(email: 'a@b.test', password: 'secret-1');

    expect(result.expiresAt, now.add(const Duration(hours: 24)));
    final sent = gateway.requests.single;
    expect(sent.route, 'POST console.gi.test/api/v1/users/login');
    expect(jsonDecode(utf8.decode(sent.body!)), {
      'email': 'a@b.test',
      'password': 'secret-1',
    });
    expect(sent.options.followRedirects, isFalse);
    expect('$result', isNot(contains(result.value)));
  });

  test('login failures are typed and carry no request', () async {
    gateway.routes['/api/v1/users/login'] = (_) =>
        jsonAnswer({'statusCode': 401, 'message': 'INVALID_CREDENTIALS'}, 401);
    await expectLater(
      cloud.login(email: 'a@b.test', password: 'secret-1'),
      fails(CloudFailureKind.invalidCredentials),
    );
    gateway.routes['/api/v1/users/login'] = (_) => jsonAnswer({}, 429, {
      'retry-after': ['42'],
    });
    await expectLater(
      cloud.login(email: 'a@b.test', password: 'secret-1'),
      throwsA(
        isA<CloudFailure>()
            .having((f) => f.kind, 'kind', CloudFailureKind.rateLimited)
            .having((f) => f.retryAfter, 'retryAfter', 42.seconds)
            .having((f) => '$f', 'text', isNot(contains('secret'))),
      ),
    );
    gateway.routes['/api/v1/users/login'] = (_) => htmlAnswer(502);
    await expectLater(
      cloud.login(email: 'a@b.test', password: 'secret-1'),
      fails(CloudFailureKind.unreachable),
    );
    gateway.routes['/api/v1/users/login'] = (_) => htmlAnswer(200);
    await expectLater(
      cloud.login(email: 'a@b.test', password: 'secret-1'),
      fails(CloudFailureKind.unexpected),
    );
    expect(gateway.requests, hasLength(4), reason: 'a POST is never retried');
  });

  test('appliances: active ones once, with the bearer token', () async {
    const other = '00000000-0000-4000-8000-000000000001';
    gateway.routes['/api/v1/appliances/mine'] = (_) => jsonAnswer([
      {'applianceId': applianceId, 'status': 'ACTIVE', 'role': 'OWNER'},
      {
        'applianceId': applianceId,
        'status': 'ACTIVE',
        'role': 'SERVICE_ACCESS',
      },
      {'applianceId': other, 'status': 'REVOKED', 'role': 'OWNER'},
      {'applianceId': 'evil.example', 'status': 'ACTIVE', 'role': 'OWNER'},
    ]);

    final list = await cloud.appliances(token);

    expect(list.single.applianceId, applianceId);
    expect(list.single.isOwner, isTrue);
    expect(
      gateway.requests.single.header('authorization'),
      'Bearer ${token.value}',
    );
  });

  test('a refused token asks for a new sign-in', () async {
    gateway.routes['/api/v1/appliances/mine'] = (_) => jsonAnswer({
      'statusCode': 401,
      'message': 'INVALID_SESSION_TOKEN',
    }, 401);
    await expectLater(
      cloud.appliances(token),
      fails(CloudFailureKind.signInRequired),
    );
  });

  group('remote session address', () {
    for (final bad in [
      'http://$applianceId.remote.gi.test/?rat=t',
      'https://$applianceId.remote.attacker.test/?rat=t',
      'https://$applianceId.gi.test.attacker.test/?rat=t',
      'https://other.remote.gi.test/?rat=t',
      'https://$applianceId.remote.gi.test:8443/?rat=t',
      'https://u@$applianceId.remote.gi.test/?rat=t',
      'https://$applianceId.remote.gi.test/x?rat=t',
      'https://$applianceId.remote.gi.test/?rat=t&next=1',
      'https://$applianceId.remote.gi.test/',
    ]) {
      test('refuses $bad', () async {
        gateway.remoteUrl = bad;
        await expectLater(
          cloud.remoteSession(token, applianceId),
          fails(CloudFailureKind.unexpected),
        );
      });
    }

    test('accepts the appliance host under the console domain', () async {
      final url = await cloud.remoteSession(token, applianceId);
      expect(url.host, remoteOrigin.host);
    });

    test('works for the deployed domain layout', () {
      expect(
        isRemoteOrigin(
          Uri.parse('https://$applianceId.remote.gi-home.example.org'),
          Uri.parse('https://console.gi-home.example.org'),
          applianceId,
        ),
        isTrue,
      );
    });
  });

  test('exchange takes the cookie and does not follow the redirect', () async {
    final url = await cloud.remoteSession(token, applianceId);

    expect(await cloud.exchange(url), 'rat-1');

    expect(gateway.requests, hasLength(2));
    expect(gateway.requests.last.header('authorization'), isNull);
  });

  test('exchange: anything but a 302 with the cookie is an error', () async {
    gateway.routes['/'] = (_) => htmlAnswer(403);
    await expectLater(
      cloud.exchange(Uri.parse('$remoteOrigin/?rat=t')),
      fails(CloudFailureKind.unexpected),
    );
    gateway.routes['/'] = (_) => jsonAnswer({});
    await expectLater(
      cloud.exchange(Uri.parse('$remoteOrigin/?rat=t')),
      fails(CloudFailureKind.unexpected),
    );
  });
}

extension on int {
  Duration get seconds => Duration(seconds: this);
}
