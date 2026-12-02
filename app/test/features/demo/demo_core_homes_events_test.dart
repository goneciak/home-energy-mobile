import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/demo/data/demo_core.dart';
import 'package:gi_home/src/features/demo/data/demo_homes.dart' show DemoHomes;

const _boiler = '9d3c6a52-1f0e-4c8b-a6d2-0b7e5f4a1c04';
const _heating = '9d3c6a52-1f0e-4c8b-a6d2-0b7e5f4a1c01';
const String _first = DemoCore.demoHomeId;
const String _second = DemoCore.demoSecondHomeId;
const String _invited = DemoCore.demoInvitedHomeId;
const String _workshop = DemoCore.demoWorkshopHomeId;
const _self = 'demo-owner';

/// The device events and the members of the demo homes: the answers GI Core
/// gives, kept in memory.
void main() {
  late DemoCore core;

  setUp(() {
    core = DemoCore.fromJsonString(
      File('assets/demo_fixtures/demo_core.json').readAsStringSync(),
      now: () => DateTime.utc(2026, 11, 20, 8),
    );
  });

  DemoReply call(String method, String path, [Object? body]) =>
      core.handle(method, '/api/v1$path', body);

  Map<String, dynamic> errorOf(DemoReply reply) =>
      reply.body! as Map<String, dynamic>;

  group('events', () {
    test('the boiler has more events than a first page, newest first', () {
      final first = DeviceEvents.fromJson(
        call('GET', '/devices/$_boiler/events').body! as Map<String, dynamic>,
      );
      final more = DeviceEvents.fromJson(
        core
                .handle(
                  'GET',
                  '/api/v1/devices/$_boiler/events',
                  null,
                  query: {'limit': '500'},
                )
                .body!
            as Map<String, dynamic>,
      );

      expect(first.events, hasLength(100));
      expect(first.deviceId, _boiler);
      expect(more.events, hasLength(160));
      expect(more.events.first.sourceEventId, '160');
      expect(more.events.last.sourceEventId, '1');
      final times = [for (final e in more.events) e.receivedAt];
      expect([...times]..sort((a, b) => b.compareTo(a)), times);
    });

    test('another device has a short journal', () {
      final events = DeviceEvents.fromJson(
        call('GET', '/devices/$_heating/events').body! as Map<String, dynamic>,
      );

      expect(events.events, hasLength(12));
    });

    test('a limit outside 1-500 and an unknown device are refused', () {
      for (final limit in ['0', '501', 'x']) {
        final reply = core.handle(
          'GET',
          '/api/v1/devices/$_boiler/events',
          null,
          query: {'limit': limit},
        );
        expect(reply.status, 400, reason: limit);
        expect(errorOf(reply)['code'], 'VALIDATION_FAILED');
      }
      final missing = call('GET', '/devices/nope/events');
      expect(missing.status, 404);
      expect(errorOf(missing)['code'], 'DEVICE_NOT_FOUND');
    });
  });

  group('homes', () {
    List<Map<String, dynamic>> homes() =>
        (call('GET', '/homes').body! as List).cast<Map<String, dynamic>>();

    test('the user owns two homes and only looks at one', () {
      expect(
        [for (final h in homes()) '${h['id']}:${h['role']}'],
        ['$_second:VIEWER', '$_first:OWNER', '$_workshop:OWNER'],
      );
    });

    test('the owner reads the members of the first home', () {
      final members = (call('GET', '/homes/$_first/members').body! as List)
          .map((m) => HomeMember.fromJson(m as Map<String, dynamic>))
          .toList();

      expect(members.map((m) => m.role), [
        HomeRole.owner,
        HomeRole.member,
        HomeRole.viewer,
      ]);
      expect(members.first.userId, _self);
    });

    test('a viewer may not, a stranger does not see the home', () {
      final viewer = call('GET', '/homes/$_second/members');
      expect(viewer.status, 403);
      expect(errorOf(viewer)['code'], 'HOME_FORBIDDEN');
      final stranger = call('GET', '/homes/$_invited/members');
      expect(stranger.status, 404);
      expect(errorOf(stranger)['code'], 'HOME_NOT_FOUND');
      expect(call('GET', '/homes/unknown/members').status, 404);
    });

    test('roles change, but never past the last owner', () {
      const path = '/homes/$_first/members/demo-member/role';
      expect(call('PUT', path, {'role': 'VIEWER'}).status, 204);
      expect(
        (call('GET', '/homes/$_first/members').body! as List)
            .cast<Map<String, dynamic>>()[1]['role'],
        'VIEWER',
      );
      expect(call('PUT', path, {'role': 'SERVICE'}).status, 400);
      expect(call('PUT', path, 'x').status, 400);
      final last = call('PUT', '/homes/$_first/members/$_self/role', {
        'role': 'MEMBER',
      });
      expect(last.status, 409);
      expect(errorOf(last)['code'], 'LAST_OWNER');
      expect(
        call('PUT', '/homes/$_first/members/nobody/role', {
          'role': 'MEMBER',
        }).status,
        404,
      );
      expect(
        call('PUT', '/homes/$_second/members/x/role', {'role': 'OWNER'}).status,
        403,
      );
      expect(
        call('PUT', '/homes/$_invited/members/x/role', {
          'role': 'OWNER',
        }).status,
        404,
      );
    });

    test('a promoted member lets the owner step down', () {
      call('PUT', '/homes/$_first/members/demo-member/role', {'role': 'OWNER'});

      expect(
        call('PUT', '/homes/$_first/members/$_self/role', {
          'role': 'MEMBER',
        }).status,
        204,
      );
      // No longer an owner: the list is not theirs to read.
      expect(call('GET', '/homes/$_first/members').status, 403);
    });

    test('an owner removes a member, anyone may leave', () {
      expect(call('DELETE', '/homes/$_first/members/demo-viewer').status, 204);
      expect(call('DELETE', '/homes/$_first/members/demo-viewer').status, 404);
      final last = call('DELETE', '/homes/$_first/members/$_self');
      expect(last.status, 409);
      expect(errorOf(last)['code'], 'LAST_OWNER');
      expect(call('DELETE', '/homes/$_second/members/other').status, 403);

      expect(call('DELETE', '/homes/$_second/members/$_self').status, 204);
      expect([for (final h in homes()) h['id']], [_first, _workshop]);
      expect(call('DELETE', '/homes/$_second/members/$_self').status, 404);
    });

    test('the demo invitation joins a third home, once', () {
      final accepted = call('POST', '/homes/invitations/accept', {
        'token': DemoHomes.invitationToken,
      });

      expect(accepted.status, 200);
      expect(accepted.body, {'homeId': _invited, 'role': 'MEMBER'});
      expect(
        [for (final h in homes()) h['id']],
        [_invited, _second, _first, _workshop],
      );
      final again = call('POST', '/homes/invitations/accept', {
        'token': DemoHomes.invitationToken,
      });
      expect(again.status, 404);
      expect(errorOf(again)['code'], 'INVITE_INVALID');
    });

    test('another token or a malformed body is INVITE_INVALID', () {
      for (final body in <Object?>[
        {'token': 'nope'},
        {'other': 1},
        'x',
        null,
      ]) {
        final reply = call('POST', '/homes/invitations/accept', body);
        expect(reply.status, 404);
        expect(errorOf(reply)['code'], 'INVITE_INVALID');
      }
    });
  });
}
