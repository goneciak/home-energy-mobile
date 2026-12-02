/// Live contract of homes: detection on a GI Core with and without them, the
/// list per account, `homeId` scoping and the access errors.
///
/// Against a Core without homes only the detection group runs. The groups that
/// need a second home run against a multi-home seed
/// (`tools/dev-up.ps1 -Contract -Seed -MultiHome`) and are skipped elsewhere.
///
/// Safety: no test sends a command to a real entity. The writes that must
/// succeed (a role change used to prove that the instance role still gates a
/// home owner, a rename of the first home, a move of a device of the second
/// home) are reverted. Up to five logins.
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
  GiEndpoints.homesList,
  GiEndpoints.devicesList,
  GiEndpoints.roomsList,
  GiEndpoints.automationsList,
  GiEndpoints.weatherCurrent,
  GiEndpoints.homeRename,
  GiEndpoints.deviceHomeAssign,
];

/// A valid UUID that no home has.
const _unknownHome = '00000000-0000-4000-8000-000000000000';

Future<void> main() async {
  final base = ContractEnv.coreUrl;
  final probe = await ContractEnv.probe(base);
  final skip = ContractEnv.skipReason(base, probe) ?? false;

  group('homes', skip: skip, () {
    late Dio raw;
    late GiCoreClient owner;
    late HomeDiscovery found;
    final clients = <String, GiCoreClient>{};

    Future<GiCoreClient> signIn(String key) async {
      if (clients[key] case final existing?) return existing;
      final account = switch (key) {
        'OWNER' => ContractEnv.owner()!,
        'NOHOME' => ContractEnv.noHomeAccount()!,
        _ => ContractEnv.seededAccount(key),
      };
      final client = strictClient(
        address: probe!.address,
        vault: InMemoryTokenVault(),
        expectedInitializedAt: probe.setup.initializedAt,
      );
      await respectingLoginLimit(
        () => client.login(email: account.email, password: account.password),
      );
      return clients[key] = client;
    }

    Future<Response<Object?>> send(
      GiCoreClient client,
      String method,
      String path, {
      Map<String, Object?>? query,
      Object? data,
    }) async => await raw.request<Object?>(
      path,
      queryParameters: query,
      data: data,
      options: Options(
        method: method,
        headers: {
          'authorization': 'Bearer ${await client.session.accessToken()}',
        },
      ),
    );

    setUpAll(() async {
      raw = rawDio(probe!.address);
      owner = await signIn('OWNER');
      found = await owner.discoverHomes();
    });

    tearDownAll(() async {
      for (final client in clients.values) {
        await client.close();
      }
      raw.close();
    });

    /// Runs only against a Core with homes ([multi]: with at least two).
    void homesTest(
      String description,
      Future<void> Function() body, {
      bool multi = false,
    }) => test(description, () async {
      if (found.support != HomeSupport.supported) {
        markTestSkipped('this Core has no homes');
        return;
      }
      if (multi && found.homes.length < 2) {
        markTestSkipped('not a multi-home seed');
        return;
      }
      await body();
    });

    HomeSummary defaultHome() => found.homes.singleWhere(isDefaultHome);
    HomeSummary secondHome() =>
        found.homes.singleWhere((h) => !isDefaultHome(h));

    Matcher failure<T extends ApiFailure>(String code) =>
        throwsA(isA<T>().having((f) => f.code, 'code', code));

    group('detection', () {
      test('GET /homes proves whether the Core has homes', () async {
        expect(found.support, isNot(HomeSupport.unknown), reason: '$found');
        expect(owner.homeSupport, found.support);
        if (found.support == HomeSupport.unsupported) {
          await expectLater(owner.homes(), throwsA(isA<RouteAbsentFailure>()));
        } else {
          expect(await owner.homes(), found.homes);
        }
      });

      test('without homes, homeId is rejected by the server and refused by '
          'the client', () async {
        if (found.support != HomeSupport.unsupported) {
          markTestSkipped('this Core has homes');
          return;
        }
        final response = await send(
          owner,
          'GET',
          '/devices',
          query: {'homeId': _unknownHome},
        );
        expect(response.statusCode, 400, reason: '${response.data}');
        expect(
          ApiErrorEnvelope.tryParse(response.data)?.code,
          GiErrorCodes.validationFailed,
        );
        expect(() => owner.devices(homeId: _unknownHome), throwsArgumentError);
        expect((await owner.devices()).items, isNotEmpty);
      });
    });

    group('with homes', () {
      homesTest('the owner sees owned homes, sorted by name', () async {
        expect(found.homes, isNotEmpty);
        expect(defaultHome().role, HomeRole.owner);
        final names = [for (final h in found.homes) h.name];
        expect(names, [...names]..sort());
      });

      homesTest('homeId narrows devices, rooms and automations; every item '
          'names its home', () async {
        final home = defaultHome().id;
        final devices = (await owner.devices(homeId: home)).items;
        expect(devices.where(FakeDevice.matches), isNotEmpty);
        expect(devices.map((d) => d.homeId).toSet(), {home});
        expect((await owner.device(devices.first.id)).homeId, home);
        final rooms = await owner.rooms(homeId: home);
        expect(rooms.map((r) => r.homeId).toSet(), {home});
        expect(rooms.map((r) => r.name), contains('Salon'));
        final rules = await owner.automations(homeId: home);
        expect(rules.every((r) => r.homeId == home), isTrue);
      });

      homesTest('an unknown home gives empty lists, and HOME_NOT_FOUND with a '
          'change signal where one home is meant', () async {
        expect((await owner.devices(homeId: _unknownHome)).items, isEmpty);
        expect(await owner.rooms(homeId: _unknownHome), isEmpty);
        expect(await owner.automations(homeId: _unknownHome), isEmpty);

        final changes = <HomeAccessChange>[];
        final subscription = owner.homeAccessChanges.listen(changes.add);
        addTearDown(subscription.cancel);
        await expectLater(
          owner.weatherCurrent(homeId: _unknownHome),
          failure<NotFoundFailure>(GiErrorCodes.homeNotFound),
        );
        await Future<void>.delayed(Duration.zero);
        expect(changes, [
          HomeAccessChange(
            code: GiErrorCodes.homeNotFound,
            endpointId: GiEndpoints.weatherCurrent.id,
            homeId: _unknownHome,
          ),
        ]);
      });

      homesTest('the owner renames a home; surrounding spaces are '
          'dropped', () async {
        final home = defaultHome();
        addTearDown(() => owner.renameHome(home.id, home.name));

        await owner.renameHome(home.id, '  Contract rename ');

        expect(
          (await owner.homes()).singleWhere((h) => h.id == home.id).name,
          'Contract rename',
        );
      });

      homesTest('renaming an unknown home: 404 HOME_NOT_FOUND', () async {
        await expectLater(
          owner.renameHome(_unknownHome, 'contract-unknown'),
          failure<NotFoundFailure>(GiErrorCodes.homeNotFound),
        );
      });

      homesTest('a VIEWER may neither rename the home nor move its '
          'device', () async {
        final first = defaultHome().id;
        final second = secondHome();
        final device = (await owner.devices(homeId: second.id)).items.first;
        final admin = await signIn('ADMIN');
        await admin.homes();

        await expectLater(
          admin.renameHome(second.id, 'contract-viewer'),
          failure<ForbiddenFailure>(GiErrorCodes.homeForbidden),
        );
        await expectLater(
          admin.moveDeviceToHome(device.id, first),
          failure<ForbiddenFailure>(GiErrorCodes.homeForbidden),
        );
        expect(
          (await owner.homes()).singleWhere((h) => h.id == second.id).name,
          second.name,
        );
        expect((await owner.device(device.id)).homeId, second.id);
      }, multi: true);

      homesTest('a move to an unknown home, or of a foreign device, is a '
          '404', () async {
        final second = secondHome().id;
        final device = (await owner.devices(homeId: second)).items.first;
        final service = await signIn('SERVICE');
        await service.homes();

        await expectLater(
          owner.moveDeviceToHome(device.id, _unknownHome),
          failure<NotFoundFailure>(GiErrorCodes.homeNotFound),
        );
        await expectLater(
          service.moveDeviceToHome(device.id, defaultHome().id),
          failure<NotFoundFailure>(GiErrorCodes.deviceNotFound),
        );
        expect((await owner.device(device.id)).homeId, second);
      }, multi: true);

      homesTest('the owner of both homes moves a device; it leaves its '
          'room', () async {
        final first = defaultHome().id;
        final second = secondHome().id;
        final device = (await owner.devices(homeId: second)).items.first;
        final roomId = device.roomId;
        addTearDown(() async {
          await owner.moveDeviceToHome(device.id, second);
          if (roomId != null) await owner.setDeviceRoom(device.id, roomId);
        });

        await owner.moveDeviceToHome(device.id, first);

        final moved = await owner.device(device.id);
        expect(moved.homeId, first);
        expect(moved.roomId, isNull);
        expect(
          (await owner.devices(homeId: second)).items.map((d) => d.id),
          isNot(contains(device.id)),
        );
      }, multi: true);

      homesTest('each account lists its own homes and roles', () async {
        final expected = {
          'ADMIN': {'first': HomeRole.owner, 'second': HomeRole.viewer},
          'USER': {'first': HomeRole.member, 'second': HomeRole.viewer},
          'SERVICE': {'first': HomeRole.service},
          'NOHOME': <String, HomeRole>{},
        };
        for (final MapEntry(key: account, value: homes) in expected.entries) {
          final client = await signIn(account);
          expect(
            {
              for (final h in await client.homes())
                isDefaultHome(h) ? 'first' : 'second': h.role,
            },
            homes,
            reason: account,
          );
        }
      }, multi: true);

      homesTest('two homes keep their data apart', () async {
        final first = defaultHome().id;
        final second = secondHome().id;
        final a = (await owner.devices(homeId: first)).items;
        final b = (await owner.devices(homeId: second)).items;
        expect(b, isNotEmpty);
        expect(
          a.map((d) => d.id).toSet().intersection(b.map((d) => d.id).toSet()),
          isEmpty,
        );
        expect((await owner.rooms(homeId: second)).map((r) => r.name), [
          'Weranda',
        ]);
        expect(
          (await owner.devices()).items.length,
          greaterThanOrEqualTo(a.length + b.length),
        );
      }, multi: true);

      homesTest('several homes and no homeId: 422 HOME_REQUIRED', () async {
        await expectLater(
          owner.weatherCurrent(),
          failure<DomainFailure>(GiErrorCodes.homeRequired),
        );
        await expectLater(
          owner.createRoom('contract-no-home'),
          failure<DomainFailure>(GiErrorCodes.homeRequired),
        );
        final nobody = await signIn('NOHOME');
        await nobody.homes();
        expect((await nobody.devices()).items, isEmpty);
        await expectLater(
          nobody.weatherCurrent(),
          failure<DomainFailure>(GiErrorCodes.homeRequired),
        );
      }, multi: true);

      homesTest(
        'a home without access answers like a missing one: 404',
        () async {
          final second = secondHome().id;
          final foreign = (await owner.devices(homeId: second)).items.first;
          final service = await signIn('SERVICE');
          await service.homes();

          expect((await service.devices(homeId: second)).items, isEmpty);
          await expectLater(
            service.weatherCurrent(homeId: second),
            failure<NotFoundFailure>(GiErrorCodes.homeNotFound),
          );
          await expectLater(
            service.device(foreign.id),
            failure<NotFoundFailure>(GiErrorCodes.deviceNotFound),
          );
        },
        multi: true,
      );

      homesTest(
        'a VIEWER may read but not write: 403 HOME_FORBIDDEN',
        () async {
          final second = secondHome().id;
          final admin = await signIn('ADMIN');
          await admin.homes();
          expect(await admin.rooms(homeId: second), isNotEmpty);

          final change = admin.homeAccessChanges.first;
          await expectLater(
            admin.createRoom('contract-viewer', homeId: second),
            failure<ForbiddenFailure>(GiErrorCodes.homeForbidden),
          );
          expect((await change).homeId, second);
          expect(
            (await owner.rooms(homeId: second)).map((r) => r.name),
            isNot(contains('contract-viewer')),
          );
        },
        multi: true,
      );

      homesTest('owning a home does not lift the instance role: a USER may '
          'still not switch or manage rooms', () async {
        final second = secondHome().id;
        final user = await signIn('USER');
        final account = ContractEnv.seededAccount('USER');
        final members = await send(owner, 'GET', '/homes/$second/members');
        final userId =
            (members.data! as List).cast<Map<String, dynamic>>().singleWhere(
                  (m) => (m['email'] as String).toLowerCase() == account.email,
                )['userId']
                as String;
        Future<void> setRole(String role) async {
          final response = await send(
            owner,
            'PUT',
            '/homes/$second/members/$userId/role',
            data: {'role': role},
          );
          expect(response.statusCode, 204, reason: '${response.data}');
        }

        addTearDown(() => setRole('VIEWER'));
        await setRole('OWNER');
        expect(
          (await user.homes()).singleWhere((h) => h.id == second).role,
          HomeRole.owner,
        );
        final device = (await user.devices(homeId: second)).items.first;
        // The entity does not exist: nothing could switch either way.
        await expectLater(
          user.setSwitchState(device.id, 'contract-no-entity', state: false),
          failure<ForbiddenFailure>(GiErrorCodes.forbidden),
        );
        await expectLater(
          user.createRoom('contract-user-owner', homeId: second),
          failure<ForbiddenFailure>(GiErrorCodes.forbidden),
        );
      }, multi: true);
    });
  });
}
