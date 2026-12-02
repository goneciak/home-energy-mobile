import 'package:gi_core_api/gi_core_api.dart';
import 'package:test/test.dart';

import 'support/fake_core.dart';

const _deviceId = '5f0c1b9e-3a7d-4c2e-8b6f-0d1e2f3a4b5c';
const _roomId = '4b1e2f7a-8c3d-4e5f-9a6b-7c8d9e0f1a03';
const _ruleId = 'cm3x1ent00001111bbbb2222';
const _enabledPath = '/automations/$_ruleId/enabled';
const _rulePath = '/automations/$_ruleId';

void main() {
  late FakeCore core;
  late GiCoreClient client;

  setUp(() async {
    core = FakeCore();
    client = testClient(core, decodeMode: DecodeMode.strict);
    core.on(
      'POST',
      '/auth/login',
      (_) => FakeResponse.json(
        loginBody(),
        headers: {
          'set-cookie': [setCookieFor(testCookieValue1)],
        },
      ),
    );
    await client.login(email: 'a@b.c', password: 'pw');
  });

  tearDown(() => client.close());

  group('catalog', () {
    test('the new endpoints are OWNER/ADMIN only', () {
      final all = [
        GiEndpoints.automationsList,
        GiEndpoints.automationsSetEnabled,
        GiEndpoints.automationsDelete,
        GiEndpoints.roomsCreate,
        GiEndpoints.roomsUpdate,
      ];
      for (final endpoint in all) {
        expect(endpoint.allows(UserRole.owner), isTrue);
        expect(endpoint.allows(UserRole.admin), isTrue);
        expect(endpoint.allows(UserRole.user), isFalse, reason: '$endpoint');
        expect(endpoint.allows(UserRole.service), isFalse);
      }
      for (final endpoint in all.skip(1)) {
        expect(endpoint.maxRetries, 0, reason: '$endpoint');
        expect(endpoint.timeout, TimeoutClass.write);
      }
      expect(GiEndpoints.automationsList.isIdempotent, isTrue);
      expect(GiEndpoints.automationsDelete.method, HttpMethod.delete);
      expect(
        GiEndpoints.automationsSetEnabled.resolvePath({'id': _ruleId}),
        _enabledPath,
      );
    });
  });

  group('automations', () {
    test('decode rules with every trigger flavour', () async {
      core.on(
        'GET',
        '/automations',
        (_) => FakeResponse.json(
          fixtureJson('AutomationsController_list/rules_handwritten.json'),
        ),
      );

      final rules = await client.automations();

      expect(rules, hasLength(3));
      final pump = rules.first;
      final trigger = pump.trigger as NumericThresholdTrigger;
      expect(trigger.target.roleCode, 'boiler_temperature');
      expect(trigger.operator, AutomationOperator.gte);
      expect(trigger.threshold, 60);
      expect(pump.conditions.single, isA<EntityCompareCondition>());
      final action = pump.actions.single as SetSwitchAction;
      expect(action.state, isTrue);
      expect(action.target.roleCode, 'circulation_pump');
      expect(pump.executions.map((e) => e.status), [
        AutomationExecutionStatus.succeeded,
        AutomationExecutionStatus.failed,
      ]);
      expect(pump.executions.last.errorCode, 'HEATING_SUSPENDED');

      final byEntity = rules[1];
      expect(byEntity.enabled, isFalse);
      expect(
        (byEntity.trigger as EntityValueChangedTrigger).target.entityId,
        'temp-boiler',
      );

      final unknown = rules[2];
      expect(unknown.trigger, isA<UnknownAutomationTrigger>());
      expect(unknown.conditions.single, isA<UnknownAutomationCondition>());
      expect(unknown.actions.single, isA<UnknownAutomationAction>());
      expect(unknown.lastError, 'HEATING_SUSPENDED');
      expect(
        unknown.executions.single.status,
        AutomationExecutionStatus.running,
      );
      expect(unknown.executions.single.finishedAt, isNull);
    });

    test('an empty list decodes', () async {
      core.on(
        'GET',
        '/automations',
        (_) => FakeResponse.json(
          fixtureJson('AutomationsController_list/empty_handwritten.json'),
        ),
      );

      expect(await client.automations(), isEmpty);
    });

    test('malformed trigger parts never throw', () {
      expect(AutomationTrigger.fromJson(null), isA<UnknownAutomationTrigger>());
      expect(AutomationTrigger.fromJson('x'), isA<UnknownAutomationTrigger>());
      expect(
        AutomationTrigger.fromJson(const {
          'type': 'numeric_threshold',
          'roleCode': 'a',
          'operator': 'between',
          'threshold': 3,
        }),
        isA<UnknownAutomationTrigger>(),
      );
      expect(
        AutomationTrigger.fromJson(const {
          'type': 'numeric_threshold',
          'roleCode': 'a',
          'operator': 'lt',
          'threshold': 'cold',
        }),
        isA<UnknownAutomationTrigger>(),
      );
      expect(
        AutomationCondition.fromJson(1),
        isA<UnknownAutomationCondition>(),
      );
      expect(
        AutomationCondition.fromJson(const {
          'type': 'entity_compare',
          'roleCode': 'a',
          'operator': 'eq',
          'value': <String>[],
        }),
        isA<UnknownAutomationCondition>(),
      );
      expect(AutomationAction.fromJson(null), isA<UnknownAutomationAction>());
      expect(
        AutomationAction.fromJson(const {'type': 'set_switch', 'state': 'on'}),
        isA<UnknownAutomationAction>(),
      );
    });

    test('unknown parts keep their raw JSON and round-trip', () {
      const raw = {'type': 'time_of_day', 'at': '06:30'};
      final trigger = AutomationTrigger.fromJson(raw);

      expect((trigger as UnknownAutomationTrigger).raw, raw);
      expect(trigger.toJson(), raw);
      expect(trigger, AutomationTrigger.fromJson(const {...raw}));
      expect(
        trigger == AutomationTrigger.fromJson(const {'type': 'x'}),
        isFalse,
      );
    });

    test('known parts round-trip with equality', () {
      final trigger = AutomationTrigger.fromJson(const {
        'type': 'numeric_threshold',
        'entityId': 'e1',
        'operator': 'lte',
        'threshold': 4.5,
      });
      expect(trigger.toJson(), {
        'type': 'numeric_threshold',
        'entityId': 'e1',
        'operator': 'lte',
        'threshold': 4.5,
      });
      expect(trigger, AutomationTrigger.fromJson(trigger.toJson()));
      final condition = AutomationCondition.fromJson(const {
        'type': 'entity_compare',
        'roleCode': 'r',
        'operator': 'ne',
        'value': 'on',
      });
      expect(condition, AutomationCondition.fromJson(condition.toJson()));
      final action = AutomationAction.fromJson(const {
        'type': 'set_switch',
        'roleCode': 'r',
        'state': false,
      });
      expect(action, AutomationAction.fromJson(action.toJson()));
      expect(action.toJson()['state'], isFalse);
    });

    test('an unknown execution status decodes to unknown', () {
      final execution = AutomationExecution.fromJson({
        'id': 'x',
        'status': 'PAUSED',
        'startedAt': '2026-11-20T10:00:00.000Z',
      });

      expect(execution.status, AutomationExecutionStatus.unknown);
      expect(execution.triggerData, isEmpty);
    });

    test('setAutomationEnabled sends exactly {enabled}', () async {
      core.on(
        'PATCH',
        _enabledPath,
        (_) => FakeResponse.json(
          fixtureJson(
            'AutomationsController_setEnabled/enabled_handwritten.json',
          ),
        ),
      );

      final rule = await client.setAutomationEnabled(_ruleId, enabled: true);

      expect(core.requestsTo('PATCH', _enabledPath).single.json, {
        'enabled': true,
      });
      expect(rule.enabled, isTrue);
      expect(rule.executions, isEmpty);
    });

    test('a failed enable is not retried', () async {
      core.on(
        'PATCH',
        _enabledPath,
        (_) => FakeResponse.html('<html/>', status: 503),
      );

      await expectLater(
        client.setAutomationEnabled(_ruleId, enabled: false),
        throwsA(isA<ServerFailure>()),
      );
      expect(core.requestsTo('PATCH', _enabledPath), hasLength(1));
    });

    test('deleteAutomation accepts 200 {deleted: true}', () async {
      core.on(
        'DELETE',
        _rulePath,
        (_) => FakeResponse.json(
          fixtureJson('AutomationsController_remove/deleted_handwritten.json'),
        ),
      );

      await client.deleteAutomation(_ruleId);

      expect(core.requestsTo('DELETE', _rulePath), hasLength(1));
    });

    test('deleteAutomation rejects an unconfirmed delete', () async {
      core.on(
        'DELETE',
        _rulePath,
        (_) => FakeResponse.json({'deleted': false}),
      );

      await expectLater(
        client.deleteAutomation(_ruleId),
        throwsA(isA<UnexpectedShapeFailure>()),
      );
    });

    test('AUTOMATION_NOT_FOUND maps to NotFoundFailure', () async {
      core.on(
        'DELETE',
        _rulePath,
        (_) => FakeResponse.error(404, GiErrorCodes.automationNotFound),
      );

      await expectLater(
        client.deleteAutomation(_ruleId),
        throwsA(
          isA<NotFoundFailure>().having(
            (f) => f.code,
            'code',
            'AUTOMATION_NOT_FOUND',
          ),
        ),
      );
    });

    test('a 403 maps to ForbiddenFailure', () async {
      core.on(
        'GET',
        '/automations',
        (_) => FakeResponse.error(403, GiErrorCodes.forbidden),
      );

      await expectLater(client.automations(), throwsA(isA<ForbiddenFailure>()));
    });
  });

  group('rooms', () {
    test('createRoom sends only the keys that are set', () async {
      core.on(
        'POST',
        '/rooms',
        (_) => FakeResponse.json(
          fixtureJson('RoomsController_create/created_handwritten.json'),
          status: 201,
        ),
      );

      final room = await client.createRoom('  Sypialnia ');
      await client.createRoom(
        'Sypialnia',
        description: 'Piętro',
        sortOrder: 10,
      );

      final requests = core.requestsTo('POST', '/rooms');
      expect(requests.first.json, {'name': 'Sypialnia'});
      expect(requests.last.json, {
        'name': 'Sypialnia',
        'description': 'Piętro',
        'sortOrder': 10,
      });
      expect(room.id, _roomId);
      expect(room.sortOrder, 10);
    });

    test('createRoom validates before sending', () {
      expect(() => client.createRoom('  '), throwsArgumentError);
      expect(() => client.createRoom('a' * 121), throwsArgumentError);
      expect(
        () => client.createRoom('a', description: 'd' * 501),
        throwsArgumentError,
      );
      expect(() => client.createRoom('a', sortOrder: -1), throwsArgumentError);
      expect(
        () => client.createRoom('a', sortOrder: 10001),
        throwsArgumentError,
      );
      expect(core.requestsTo('POST', '/rooms'), isEmpty);
    });

    test('ROOM_NAME_EXISTS maps to a DomainFailure with status 409', () async {
      core.on(
        'POST',
        '/rooms',
        (_) => FakeResponse.json(
          fixtureJson(
            'RoomsController_create/error_name_exists_handwritten.json',
          ),
          status: 409,
        ),
      );

      await expectLater(
        client.createRoom('Salon'),
        throwsA(
          isA<DomainFailure>()
              .having((f) => f.code, 'code', 'ROOM_NAME_EXISTS')
              .having((f) => f.statusCode, 'status', 409),
        ),
      );
      expect(core.requestsTo('POST', '/rooms'), hasLength(1));
    });

    test('updateRoom sends only the given keys', () async {
      core.on(
        'PATCH',
        '/rooms/$_roomId',
        (_) => FakeResponse.json(
          fixtureJson('RoomsController_update/renamed_handwritten.json'),
        ),
      );

      final room = await client.updateRoom(_roomId, name: 'Sypialnia rodziców');
      await client.updateRoom(_roomId, clearDescription: true);
      await client.updateRoom(_roomId, description: 'Nowy', sortOrder: 0);

      final requests = core.requestsTo('PATCH', '/rooms/$_roomId');
      expect(requests[0].json, {'name': 'Sypialnia rodziców'});
      expect(requests[1].json, {'description': null});
      expect(requests[2].json, {'description': 'Nowy', 'sortOrder': 0});
      expect(room.name, 'Sypialnia rodziców');
    });

    test('updateRoom rejects contradictory description arguments', () {
      expect(
        () => client.updateRoom(
          _roomId,
          description: 'x',
          clearDescription: true,
        ),
        throwsArgumentError,
      );
    });

    test('ROOM_NOT_FOUND maps to NotFoundFailure', () async {
      core.on(
        'PATCH',
        '/rooms/$_roomId',
        (_) => FakeResponse.error(404, GiErrorCodes.roomNotFound),
      );

      await expectLater(
        client.updateRoom(_roomId, name: 'x'),
        throwsA(isA<NotFoundFailure>()),
      );
    });
  });

  group('setDeviceRoom', () {
    setUp(() {
      core.on(
        'PATCH',
        '/devices/$_deviceId',
        (_) => FakeResponse.json(
          fixtureJson('DevicesController_update/suspended_handwritten.json'),
        ),
      );
    });

    test('sends exactly {roomId: uuid}', () async {
      await client.setDeviceRoom(_deviceId, _roomId);

      expect(core.requestsTo('PATCH', '/devices/$_deviceId').single.json, {
        'roomId': _roomId,
      });
    });

    test('sends exactly {roomId: null} to unassign', () async {
      final device = await client.setDeviceRoom(_deviceId, null);

      final json = core.requestsTo('PATCH', '/devices/$_deviceId').single.json!;
      expect(json, {'roomId': null});
      expect(json.containsKey('roomId'), isTrue);
      expect(device.id, _deviceId);
    });
  });
}
