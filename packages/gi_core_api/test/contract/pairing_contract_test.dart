/// Live contract of device pairing, as far as a stack without GI Cloud, a
/// Supervisor and a physical device can go: who is refused, what an unknown
/// pairing answers, what a claim answers while the cloud cannot be reached
/// and an unpairing the cloud does not confirm. A claim that succeeds, a
/// wrong code (only GI Cloud judges codes) and the states of an open pairing
/// cannot be reproduced here.
///
/// Safety: claims and unpairing run only against a contract stack, whose
/// `SUPERVISOR_BASE_URL` is a closed loopback port (contract/contract.env),
/// so no pairing request leaves GI Core. The one device unpaired is created
/// for the test and deleted afterwards. A Core without pairing is only asked
/// whether the route is absent. Up to two logins.
@Tags(['contract'])
library;

import 'package:dio/dio.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:test/test.dart';

import 'support/contract_env.dart';

/// Catalog entries this file exercises live (plan §6.2, §19.1). Read by
/// `test/catalog_coverage_test.dart` and scanned by
/// `tools/gen_backend_contract.dart`.
const liveCoverage = <Endpoint>[
  GiEndpoints.authLogin,
  GiEndpoints.devicePairingClaim,
  GiEndpoints.devicePairingStatus,
  GiEndpoints.devicePairingCancel,
  GiEndpoints.deviceUnpair,
];

/// A valid UUID that nothing has.
const _unknown = '00000000-0000-4000-8000-000000000000';

/// Complete, so that the client sends it; no cloud ever sees it.
const _code = '4F7K-2PQ9';

Future<void> main() async {
  final base = ContractEnv.coreUrl;
  final probe = await ContractEnv.probe(base);
  final skip = ContractEnv.skipReason(base, probe) ?? false;

  group('device pairing', skip: skip, () {
    late Dio raw;
    late GiCoreClient owner;
    String? homeId;
    var seeded = false;
    var supported = false;

    Future<GiCoreClient> signIn(
      ({String email, String password}) account,
    ) async {
      final client = strictClient(
        address: probe!.address,
        vault: InMemoryTokenVault(),
        expectedInitializedAt: probe.setup.initializedAt,
      );
      await respectingLoginLimit(
        () => client.login(email: account.email, password: account.password),
      );
      return client;
    }

    Future<Response<Object?>> send(
      GiCoreClient client,
      String method,
      String path, {
      Object? data,
    }) async => await raw.request<Object?>(
      path,
      data: data,
      options: Options(
        method: method,
        headers: {
          'authorization': 'Bearer ${await client.session.accessToken()}',
        },
      ),
    );

    Matcher failsWith(String code) =>
        throwsA(isA<ApiFailure>().having((f) => f.code, 'code', code));

    /// Marks the test skipped on a Core without pairing or outside a
    /// contract stack.
    bool cannotRun({bool writes = false}) {
      if (!supported) {
        markTestSkipped('this GI Core has no pairing');
        return true;
      }
      if (writes && !seeded) {
        markTestSkipped('claims and unpairing run on a contract stack only');
        return true;
      }
      return false;
    }

    setUpAll(() async {
      raw = rawDio(probe!.address);
      owner = await signIn(ContractEnv.owner()!);
      homeId = await contractHomeId(owner);
      homeId ??= (await owner.discoverHomes()).homes.firstOrNull?.id;
      seeded = isContractSeeded((await owner.devices(homeId: homeId)).items);
      try {
        await owner.pairingStatus(_unknown);
      } on RouteAbsentFailure {
        supported = false;
      } on ApiFailure catch (failure) {
        supported = failure.code == GiErrorCodes.pairingNotFound;
        if (!supported) rethrow;
      }
    });

    test('an unknown pairing is not found, by status and by cancel', () async {
      if (cannotRun()) return;
      await expectLater(
        owner.pairingStatus(_unknown),
        failsWith(GiErrorCodes.pairingNotFound),
      );
      await expectLater(
        owner.cancelPairing(_unknown),
        failsWith(GiErrorCodes.pairingNotFound),
      );
    });

    test('nobody without a session reaches pairing', () async {
      if (cannotRun()) return;
      final response = await raw.get<Object?>('/device-pairing/$_unknown');
      expect(response.statusCode, 401);
    });

    test('an account with the USER role is refused everything', () async {
      if (cannotRun(writes: true)) return;
      final user = await signIn(ContractEnv.seededAccount('USER'));
      await user.discoverHomes();
      for (final request in <Future<Object?> Function()>[
        () => user.claimPairing(code: _code, name: 'x', homeId: homeId!),
        () => user.pairingStatus(_unknown),
        () => user.cancelPairing(_unknown),
        () => user.unpairDevice(_unknown),
      ]) {
        await expectLater(request(), throwsA(isA<ForbiddenFailure>()));
      }
    });

    test('a claim for a home that does not exist is refused', () async {
      if (cannotRun(writes: true)) return;
      await expectLater(
        owner.claimPairing(code: _code, name: 'x', homeId: _unknown),
        throwsA(
          isA<ApiFailure>().having(
            (f) => f.code,
            'code',
            anyOf(GiErrorCodes.homeNotFound, GiErrorCodes.homeForbidden),
          ),
        ),
      );
    });

    test('a code the server will not even look at is a bad request', () async {
      if (cannotRun(writes: true)) return;
      final response = await send(
        owner,
        'POST',
        '/device-pairing',
        data: {'code': '123', 'name': 'x', 'homeId': homeId},
      );
      expect(response.statusCode, 400);
    });

    test(
      'without a Supervisor a claim says the cloud is unreachable',
      () async {
        if (cannotRun(writes: true)) return;
        await expectLater(
          owner.claimPairing(code: _code, name: 'Kocioł', homeId: homeId!),
          failsWith(GiErrorCodes.pairingCloudUnreachable),
        );
      },
    );

    test(
      'unpairing without the cloud releases the device and says so',
      () async {
        if (cannotRun(writes: true)) return;
        final serial =
            'CONTRACT-UNPAIR-${DateTime.now().millisecondsSinceEpoch}';
        final created = await send(
          owner,
          'POST',
          '/devices',
          data: {
            'name': 'Contract unpair',
            'serialNumber': serial,
            'homeId': homeId,
          },
        );
        expect(created.statusCode, 201);
        final id = (created.data! as Map<String, dynamic>)['id'] as String;
        addTearDown(() async {
          final removed = await send(owner, 'DELETE', '/devices/$id');
          printOnFailure('delete of the test device: ${removed.statusCode}');
        });

        final result = await owner.unpairDevice(id);

        expect(result.deviceId, id);
        expect(result.unpaired, isTrue);
        expect(result.cloudIdentityRevoked, isFalse);
        final after = await send(owner, 'GET', '/devices/$id');
        expect((after.data! as Map<String, dynamic>)['serialNumber'], isNull);
      },
    );

    test('unpairing a device that does not exist is not found', () async {
      if (cannotRun(writes: true)) return;
      await expectLater(
        owner.unpairDevice(_unknown),
        failsWith(GiErrorCodes.deviceNotFound),
      );
    });
  });
}
