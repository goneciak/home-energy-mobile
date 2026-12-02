import 'package:gi_core_api/gi_core_api.dart';
import 'package:test/test.dart';

import 'support/fake_core.dart';

const _homeId = '0a93048f-1c17-495f-9d0e-19b200f5651a';
const _pairingId = '5a1f0000-0000-4000-8000-0000000000a1';
const _deviceId = '00000000-0000-4000-8000-0000000000b1';

Map<String, Object?> _envelope(int status, String code) => {
  'statusCode': status,
  'code': code,
  'message': code,
  'path': '/api/v1/device-pairing',
  'requestId': 'r-1',
  'timestamp': '2026-12-02T10:00:00.000Z',
};

/// Pairing a device by code and unpairing it (GI Core 8644a96).
void main() {
  group('the code', () {
    test('is normalised like GI UI does it', () {
      expect(normalizePairingCode('4f7k2pq9'), '4F7K-2PQ9');
      expect(normalizePairingCode(' 4f7k - 2pq9 99'), '4F7K-2PQ9');
      expect(normalizePairingCode('o1il'), '0111');
      expect(normalizePairingCode('uab'), 'AB');
      expect(normalizePairingCode(''), '');
    });

    test('is complete with eight symbols of the alphabet', () {
      expect(isPairingCodeComplete('4F7K-2PQ9'), isTrue);
      expect(isPairingCodeComplete('4F7K-2PQ'), isFalse);
      expect(isPairingCodeComplete('4F7K-2PQU'), isFalse);
    });
  });

  test('the endpoints are owner and admin writes or reads without retries', () {
    for (final endpoint in [
      GiEndpoints.devicePairingClaim,
      GiEndpoints.devicePairingStatus,
      GiEndpoints.devicePairingCancel,
      GiEndpoints.deviceUnpair,
    ]) {
      expect(endpoint.addedIn, pairingBackendRef, reason: endpoint.id);
      expect(endpoint.maxRetries, 0);
      expect(endpoint.roles, {UserRole.owner, UserRole.admin});
    }
  });

  group('calls', () {
    late FakeCore core;
    late GiCoreClient client;

    setUp(() async {
      core = FakeCore();
      client = testClient(core, decodeMode: DecodeMode.strict);
      core
        ..on(
          'POST',
          '/auth/login',
          (_) => FakeResponse.json(
            loginBody(),
            headers: {
              'set-cookie': [setCookieFor(testCookieValue1)],
            },
          ),
        )
        ..on('GET', '/homes', (_) => FakeResponse.json(<Object>[]));
      await client.login(email: 'a@b.c', password: 'pw');
      await client.discoverHomes();
    });

    tearDown(() => client.close());

    Future<DevicePairing> claim({String? roomId}) => client.claimPairing(
      code: '4F7K-2PQ9',
      name: ' Kocioł ',
      homeId: _homeId,
      roomId: roomId,
    );

    test('claim names the home and sends only what is set', () async {
      core.on(
        'POST',
        '/device-pairing',
        (_) => FakeResponse.json(
          fixtureJson(
            'DevicePairingController_claim/ok_handwritten.json',
            ref: pairingBackendRef,
          ),
          status: 201,
        ),
      );

      final pairing = await claim();

      expect(pairing.pairingId, _pairingId);
      expect(pairing.state, PairingState.awaitingConfirm);
      expect(core.requestsTo('POST', '/device-pairing').single.json, {
        'code': '4F7K-2PQ9',
        'name': 'Kocioł',
        'homeId': _homeId,
      });
    });

    test('an incomplete code or a bad name is never sent', () {
      expect(
        () => client.claimPairing(code: '4F7K', name: 'K', homeId: _homeId),
        throwsArgumentError,
      );
      expect(
        () => client.claimPairing(
          code: '4F7K-2PQ9',
          name: 'a' * 81,
          homeId: _homeId,
        ),
        throwsArgumentError,
      );
      expect(core.requestsTo('POST', '/device-pairing'), isEmpty);
    });

    test('a wrong code differs from a Core without pairing', () async {
      core.on(
        'POST',
        '/device-pairing',
        (_) => FakeResponse.json(
          fixtureJson(
            'DevicePairingController_claim/'
            'error_code_invalid_handwritten.json',
            ref: pairingBackendRef,
          ),
          status: 404,
        ),
      );
      await expectLater(
        claim(),
        throwsA(
          isA<NotFoundFailure>().having(
            (f) => f.code,
            'code',
            GiErrorCodes.pairingCodeInvalid,
          ),
        ),
      );
      core.on(
        'POST',
        '/device-pairing',
        (_) => FakeResponse.json(_envelope(404, 'HTTP_404'), status: 404),
      );
      await expectLater(claim(), throwsA(isA<RouteAbsentFailure>()));
      expect(core.requestsTo('POST', '/device-pairing'), hasLength(2));
    });

    test('a claim that failed on the server is sent once', () async {
      core.on(
        'POST',
        '/device-pairing',
        (_) => FakeResponse.json(
          _envelope(502, 'PAIRING_CLOUD_UNREACHABLE'),
          status: 502,
        ),
      );
      await expectLater(
        claim(),
        throwsA(
          isA<ServerFailure>().having(
            (f) => f.code,
            'code',
            GiErrorCodes.pairingCloudUnreachable,
          ),
        ),
      );
      expect(core.requestsTo('POST', '/device-pairing'), hasLength(1));
    });

    test('status, cancel and unpair use their routes', () async {
      core
        ..on(
          'GET',
          '/device-pairing/$_pairingId',
          (_) => FakeResponse.json(
            fixtureJson(
              'DevicePairingController_status/ok_handwritten.json',
              ref: pairingBackendRef,
            ),
          ),
        )
        ..on(
          'DELETE',
          '/device-pairing/$_pairingId',
          (_) => FakeResponse.json(
            fixtureJson(
              'DevicePairingController_cancel/ok_handwritten.json',
              ref: pairingBackendRef,
            ),
          ),
        )
        ..on(
          'POST',
          '/device-pairing/devices/$_deviceId/unpair',
          (_) => FakeResponse.json(
            fixtureJson(
              'DevicePairingController_unpair/ok_handwritten.json',
              ref: pairingBackendRef,
            ),
          ),
        );

      final status = await client.pairingStatus(_pairingId);
      expect(status.state, PairingState.completed);
      expect(status.deviceId, _deviceId);
      final cancelled = await client.cancelPairing(_pairingId);
      expect(cancelled.state, PairingState.cancelled);
      expect(cancelled.failureCode, 'CANCELLED_BY_OWNER');
      final unpaired = await client.unpairDevice(_deviceId);
      expect(unpaired.cloudIdentityRevoked, isTrue);
    });
  });
}
