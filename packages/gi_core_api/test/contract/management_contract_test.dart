/// Live contract of the v1.1 management endpoints: rooms (create, rename,
/// move a device, errors, USER gating), automations (list, enable, disable,
/// delete, USER gating).
///
/// Everything a test creates is removed again in `tearDown`, and the
/// device's original room is restored first. Two logins: the owner and the
/// seeded USER.
///
/// Safety of the automation tests: the throwaway rule is created disabled,
/// with a role code no device has and a switch-off action. It is enabled for
/// a moment to see the server's answer, but its selectors can never match an
/// entity, so it cannot run and cannot reach a heating relay. No test
/// references a real entity or asks for state `true`.
///
/// The "update available" state cannot be produced here: the contract stack
/// has no Supervisor (`GI_APPLIANCE_OWNER` unset), so the status is always
/// `configured: false` with no check. That part of the badge is covered by
/// unit, demo and mock-core tests; the capability probe test asserts the
/// empty shape and the USER 403 live.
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
  GiEndpoints.roomsList,
  GiEndpoints.roomsCreate,
  GiEndpoints.roomsUpdate,
  GiEndpoints.updateDevice,
  GiEndpoints.automationsList,
  GiEndpoints.automationsSetEnabled,
  GiEndpoints.automationsDelete,
];

/// A role code no device has, so a rule that uses it never matches.
const _neverMatchingRole = 'nonexistent_contract_role';

Future<void> main() async {
  final base = ContractEnv.coreUrl;
  final probe = await ContractEnv.probe(base);
  final skip = ContractEnv.skipReason(base, probe) ?? false;
  final runId = DateTime.now().millisecondsSinceEpoch.toRadixString(36);

  group('management endpoints', skip: skip, () {
    late Dio raw;
    late GiCoreClient owner;
    late GiCoreClient user;
    String? notSeeded;
    // Set with several homes: writes then have to name one.
    String? homeId;

    Future<Response<Object?>> asOwner(
      String method,
      String path, {
      Object? data,
    }) async => await raw.request<Object?>(
      path,
      data: data,
      options: Options(
        method: method,
        validateStatus: (_) => true,
        headers: {
          'authorization': 'Bearer ${await owner.session.accessToken()}',
        },
      ),
    );

    setUpAll(() async {
      raw = rawDio(probe!.address);
      owner = strictClient(
        address: probe.address,
        vault: InMemoryTokenVault(),
        expectedInitializedAt: probe.setup.initializedAt,
      );
      user = strictClient(
        address: probe.address,
        vault: InMemoryTokenVault(),
        expectedInitializedAt: probe.setup.initializedAt,
      );
      final ownerAccount = ContractEnv.owner();
      if (ownerAccount == null) {
        notSeeded = 'no owner credentials (tools/backend/dev.env)';
        return;
      }
      final userAccount = ContractEnv.seededAccount('USER');
      try {
        await respectingLoginLimit(
          () => owner.login(
            email: ownerAccount.email,
            password: ownerAccount.password,
          ),
        );
        await respectingLoginLimit(
          () => user.login(
            email: userAccount.email,
            password: userAccount.password,
          ),
        );
      } on UnauthorizedFailure {
        notSeeded = 'no seeded owner and USER at $base';
        return;
      }
      homeId = await contractHomeId(owner);
    });

    tearDownAll(() async {
      await owner.close();
      await user.close();
      raw.close();
    });

    void seededTest(String description, Future<void> Function() body) =>
        test(description, () async {
          if (notSeeded case final reason?) {
            markTestSkipped(reason);
            return;
          }
          await body();
        });

    Matcher failureWithCode(String code) =>
        isA<ApiFailure>().having((f) => f.code, 'code', code);

    group('rooms', () {
      final createdRooms = <String>[];
      DeviceListItem? device;
      String? originalRoomId;

      Future<Room> newRoom(String suffix) async {
        final room = await owner.createRoom(
          'contract-$runId-$suffix',
          homeId: homeId,
        );
        createdRooms.add(room.id);
        return room;
      }

      setUp(() async {
        if (notSeeded != null) return;
        final items = (await owner.devices()).items;
        device = items.firstWhere(
          FakeDevice.matches,
          orElse: () => items.first,
        );
        originalRoomId = device!.roomId;
      });

      tearDown(() async {
        if (notSeeded != null) return;
        // The device first: deleting its room would only null the link.
        final current = device;
        if (current != null) {
          try {
            await owner.setDeviceRoom(current.id, originalRoomId);
          } on Object catch (error) {
            printOnFailure('could not restore the device room: $error');
          }
        }
        for (final id in createdRooms) {
          final response = await asOwner('DELETE', '/rooms/$id');
          if (response.statusCode != 204 && response.statusCode != 404) {
            printOnFailure('room $id not deleted: ${response.statusCode}');
          }
        }
        createdRooms.clear();
      });

      seededTest('create, rename and list a room', () async {
        final room = await newRoom('a');
        expect(room.name, 'contract-$runId-a');
        expect(room.description, isNull);

        final renamed = await owner.updateRoom(
          room.id,
          name: 'contract-$runId-b',
        );
        expect(renamed.id, room.id);
        expect(renamed.name, 'contract-$runId-b');

        final listed = await owner.rooms();
        expect(listed.where((r) => r.id == room.id).map((r) => r.name), [
          'contract-$runId-b',
        ]);
        // The seeded rooms are untouched.
        expect(listed.map((r) => r.name), containsAll(['Salon', 'Kotłownia']));
      });

      seededTest(
        'moves a device into the room, out of any room, and back',
        () async {
          final room = await newRoom('move');

          final moved = await owner.setDeviceRoom(device!.id, room.id);
          expect(moved.id, device!.id);
          expect(moved.roomId, room.id);

          final unassigned = await owner.setDeviceRoom(device!.id, null);
          expect(unassigned.roomId, isNull);

          final restored = await owner.setDeviceRoom(
            device!.id,
            originalRoomId,
          );
          expect(restored.roomId, originalRoomId);
        },
      );

      seededTest('a taken name answers 409 ROOM_NAME_EXISTS', () async {
        final room = await newRoom('dup');
        await expectLater(
          owner.createRoom(room.name, homeId: homeId),
          throwsA(failureWithCode(GiErrorCodes.roomNameExists)),
        );
      });

      seededTest(
        'renaming to a taken name answers 409 ROOM_NAME_EXISTS',
        () async {
          final first = await newRoom('x');
          final second = await newRoom('y');
          await expectLater(
            owner.updateRoom(second.id, name: first.name),
            throwsA(failureWithCode(GiErrorCodes.roomNameExists)),
          );
        },
      );

      seededTest('an unknown room answers 404 ROOM_NOT_FOUND', () async {
        const unknown = '00000000-0000-4000-8000-000000000000';
        await expectLater(
          owner.updateRoom(unknown, name: 'contract-$runId-none'),
          throwsA(failureWithCode(GiErrorCodes.roomNotFound)),
        );
        await expectLater(
          owner.setDeviceRoom(device!.id, unknown),
          throwsA(failureWithCode(GiErrorCodes.roomNotFound)),
        );
      });

      seededTest('an empty name is a 400 VALIDATION_FAILED', () async {
        final response = await asOwner('POST', '/rooms', data: {'name': '   '});
        expect(response.statusCode, 400, reason: '${response.data}');
        expect(
          (response.data! as Map<String, dynamic>)['code'],
          GiErrorCodes.validationFailed,
        );
      });

      seededTest(
        'a key the server does not whitelist is rejected, which is why the '
        'device body carries only roomId',
        () async {
          final response = await asOwner(
            'PATCH',
            '/devices/${device!.id}',
            data: {'roomId': originalRoomId, 'unexpectedKey': 1},
          );
          expect(response.statusCode, 400, reason: '${response.data}');
          expect(
            (response.data! as Map<String, dynamic>)['code'],
            GiErrorCodes.validationFailed,
          );
        },
      );

      seededTest('a USER may not create or rename a room: 403', () async {
        final room = await newRoom('forbidden');
        await expectLater(
          user.createRoom('contract-$runId-user'),
          throwsA(isA<ForbiddenFailure>()),
        );
        await expectLater(
          user.updateRoom(room.id, name: 'contract-$runId-user'),
          throwsA(isA<ForbiddenFailure>()),
        );
        await expectLater(
          user.setDeviceRoom(device!.id, room.id),
          throwsA(isA<ForbiddenFailure>()),
        );
        expect((await user.rooms()).any((r) => r.id == room.id), isTrue);
      });
    });

    group('automations', () {
      final createdRules = <String>[];

      Future<String> newRule() async {
        // Disabled, never matching, switch OFF: see the library comment.
        final response = await asOwner(
          'POST',
          homeId == null ? '/automations' : '/automations?homeId=$homeId',
          data: {
            'name': 'contract-$runId',
            'enabled': false,
            'trigger': {
              'type': 'entity_value_changed',
              'roleCode': _neverMatchingRole,
            },
            'conditions': <Object>[],
            'actions': [
              {
                'type': 'set_switch',
                'roleCode': _neverMatchingRole,
                'state': false,
              },
            ],
            'cooldownSeconds': 0,
          },
        );
        expect(response.statusCode, 201, reason: '${response.data}');
        final id = (response.data! as Map<String, dynamic>)['id'] as String;
        createdRules.add(id);
        return id;
      }

      tearDown(() async {
        if (notSeeded != null) return;
        for (final id in createdRules) {
          // 404 when the test deleted it already.
          await asOwner('DELETE', '/automations/$id');
        }
        createdRules.clear();
      });

      seededTest('list, enable, disable and delete a rule', () async {
        final id = await newRule();

        final listed = await owner.automations();
        final rule = listed.singleWhere((a) => a.id == id);
        expect(rule.name, 'contract-$runId');
        expect(rule.enabled, isFalse);
        expect(rule.actions, hasLength(1));

        final enabled = await owner.setAutomationEnabled(id, enabled: true);
        expect(enabled.id, id);
        expect(enabled.enabled, isTrue);
        expect(
          (await owner.automations()).singleWhere((a) => a.id == id).enabled,
          isTrue,
        );

        final disabled = await owner.setAutomationEnabled(id, enabled: false);
        expect(disabled.enabled, isFalse);

        await owner.deleteAutomation(id);
        expect((await owner.automations()).any((a) => a.id == id), isFalse);
      });

      seededTest(
        'a repeated delete answers 404 AUTOMATION_NOT_FOUND',
        () async {
          final id = await newRule();
          await owner.deleteAutomation(id);

          await expectLater(
            owner.deleteAutomation(id),
            throwsA(failureWithCode(GiErrorCodes.automationNotFound)),
          );
          await expectLater(
            owner.setAutomationEnabled(id, enabled: true),
            throwsA(failureWithCode(GiErrorCodes.automationNotFound)),
          );
        },
      );

      seededTest('a USER is refused every automation call: 403', () async {
        final id = await newRule();
        expect(GiEndpoints.automationsList.allows(UserRole.user), isFalse);

        await expectLater(user.automations(), throwsA(isA<ForbiddenFailure>()));
        await expectLater(
          user.setAutomationEnabled(id, enabled: true),
          throwsA(isA<ForbiddenFailure>()),
        );
        await expectLater(
          user.deleteAutomation(id),
          throwsA(isA<ForbiddenFailure>()),
        );
        // Still there and still disabled.
        final rule = (await owner.automations()).singleWhere((a) => a.id == id);
        expect(rule.enabled, isFalse);
      });
    });
  });
}
