import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/automations/application/automations_notifier.dart';

import '../../support/automation_fixtures.dart';
import '../../support/fake_core_adapter.dart';
import '../../support/fixtures.dart';

void main() {
  late AutomationsCore core;
  late GiCoreClient client;

  setUp(() async {
    core = AutomationsCore([
      ruleJson(
        id: 'c1',
        enabled: false,
        lastError: 'HEATING_SUSPENDED',
        executions: [executionJson(id: 'e1')],
      ),
      ruleJson(id: 'c2', name: 'Druga'),
    ]);
    client = await core.client();
  });

  tearDown(() => client.close());

  ProviderContainer containerFor(UserRole? role) {
    final container = ProviderContainer(
      overrides: core.overrides(client, role ?? UserRole.owner),
    );
    addTearDown(container.dispose);
    return container;
  }

  for (final role in [UserRole.user, UserRole.service]) {
    test('$role: nothing is requested and nothing can be written', () async {
      final container = containerFor(role);

      expect(container.read(automationsAllowedProvider), isFalse);
      expect(await container.read(automationsProvider.future), isEmpty);
      expect(
        await container.read(automationEntityNamesProvider.future),
        isEmpty,
      );
      final result = await container
          .read(automationActionsProvider.notifier)
          .setEnabled('c1', enabled: true);
      final deleted = await container
          .read(automationActionsProvider.notifier)
          .delete('c1');

      expect(result, isA<AutomationWriteFailed>());
      expect(deleted, isA<AutomationWriteFailed>());
      expect(core.adapter.requests, isEmpty);
    });
  }

  for (final role in [UserRole.owner, UserRole.admin]) {
    test('$role reads the rules', () async {
      final rules = await containerFor(role).read(automationsProvider.future);

      expect(rules.map((r) => r.id), ['c1', 'c2']);
      expect(core.automationCalls, ['GET /api/v1/automations']);
    });
  }

  test('a failing device detail does not discard the other names', () async {
    final good = entityRichDetailJson();
    final goodId = good['id']! as String;
    core.adapter.routes.addAll({
      'GET /api/v1/devices': (_) => jsonReply({
        'items': [
          {...fixtureDeviceJson(), 'id': 'bad-device'},
          {...fixtureDeviceJson(), 'id': goodId},
        ],
        'page': 1,
        'total': 2,
        'totalPages': 1,
        'limit': 100,
      }),
      'GET /api/v1/devices/bad-device': (_) =>
          jsonReply(errorEnvelope(500, 'HTTP_500'), status: 500),
      'GET /api/v1/devices/$goodId': (_) => jsonReply(good),
    });

    final names = await containerFor(UserRole.owner)
        .read(automationEntityNamesProvider.future);

    expect(names['ent-supply']?.name, 'Temperatura zasilania');
  });

  test('an unfiltered device list that spans several homes yields no names '
      'and no detail is read', () async {
    final good = entityRichDetailJson();
    final goodId = good['id']! as String;
    core.adapter.routes.addAll({
      'GET /api/v1/devices': (_) => jsonReply({
        'items': [
          {...fixtureDeviceJson(), 'id': 'in-a', 'homeId': 'home-a'},
          {...fixtureDeviceJson(), 'id': goodId, 'homeId': 'home-b'},
        ],
        'page': 1,
        'total': 2,
        'totalPages': 1,
        'limit': 100,
      }),
      'GET /api/v1/devices/$goodId': (_) => jsonReply(good),
    });

    final names = await containerFor(UserRole.owner)
        .read(automationEntityNamesProvider.future);

    expect(names, isEmpty);
    expect(
      core.adapter.requests.where((r) => r.path.contains('/devices/')),
      isEmpty,
    );
  });

  test('enabling shows the server row and keeps the executions', () async {
    final container = containerFor(UserRole.owner)
      ..listen(automationsProvider, (_, _) {})
      ..listen(automationActionsProvider, (_, _) {});
    await container.read(automationsProvider.future);

    final result = await container
        .read(automationActionsProvider.notifier)
        .setEnabled('c1', enabled: true);

    expect(result, isA<AutomationWritten>());
    final rule = container.read(automationsProvider).requireValue.first;
    expect(rule.enabled, isTrue);
    expect(rule.lastError, isNull);
    expect(rule.executions.single.id, 'e1');
    final request = core.adapter.requests.last;
    expect(request.data, {'enabled': true});
  });

  test('the list does not change before the server answers', () async {
    final container = containerFor(UserRole.owner)
      ..listen(automationsProvider, (_, _) {})
      ..listen(automationActionsProvider, (_, _) {});
    await container.read(automationsProvider.future);
    core.hold = Completer<void>();

    final pending = container
        .read(automationActionsProvider.notifier)
        .setEnabled('c1', enabled: true);
    await Future<void>.delayed(Duration.zero);

    expect(container.read(automationActionsProvider), {'c1'});
    expect(
      container.read(automationsProvider).requireValue.first.enabled,
      false,
    );
    // A second tap while in flight is ignored: no second request.
    final again = await container
        .read(automationActionsProvider.notifier)
        .setEnabled('c1', enabled: true);
    expect(again, isA<AutomationWriteFailed>());

    core.hold!.complete();
    await pending;

    expect(container.read(automationActionsProvider), isEmpty);
    expect(
      container.read(automationsProvider).requireValue.first.enabled,
      true,
    );
    expect(
      core.adapter.requestedRoutes.where((r) => r.startsWith('PATCH')).length,
      1,
    );
  });

  test('a failed write leaves the list as it was and is not retried', () async {
    final container = containerFor(UserRole.owner)
      ..listen(automationsProvider, (_, _) {})
      ..listen(automationActionsProvider, (_, _) {});
    await container.read(automationsProvider.future);
    core.writeFailure = (500, 'HTTP_500');

    final result = await container
        .read(automationActionsProvider.notifier)
        .setEnabled('c1', enabled: true);

    expect(result, isA<AutomationWriteFailed>());
    expect(
      container.read(automationsProvider).requireValue.first.enabled,
      false,
    );
    expect(container.read(automationActionsProvider), isEmpty);
    expect(
      core.adapter.requestedRoutes.where((r) => r.startsWith('PATCH')).length,
      1,
    );
  });

  test('404 AUTOMATION_NOT_FOUND reloads the list', () async {
    final container = containerFor(UserRole.owner)
      ..listen(automationsProvider, (_, _) {})
      ..listen(automationActionsProvider, (_, _) {});
    await container.read(automationsProvider.future);
    core
      ..writeFailure = (404, 'AUTOMATION_NOT_FOUND')
      ..rules.removeWhere((r) => r['id'] == 'c1');

    final result = await container
        .read(automationActionsProvider.notifier)
        .delete('c1');
    final rules = await container.read(automationsProvider.future);

    expect(result, isA<AutomationGone>());
    expect(rules.map((r) => r.id), ['c2']);
    expect(
      core.adapter.requestedRoutes.where((r) => r == 'GET /api/v1/automations'),
      hasLength(2),
    );
  });

  test('another 404 is a plain failure', () async {
    final container = containerFor(UserRole.owner)
      ..listen(automationsProvider, (_, _) {})
      ..listen(automationActionsProvider, (_, _) {});
    await container.read(automationsProvider.future);
    core.writeFailure = (404, 'SOMETHING_ELSE');

    final result = await container
        .read(automationActionsProvider.notifier)
        .delete('c1');

    expect(result, isA<AutomationWriteFailed>());
  });

  test('deleting removes the rule after the 200', () async {
    final container = containerFor(UserRole.owner)
      ..listen(automationsProvider, (_, _) {})
      ..listen(automationActionsProvider, (_, _) {});
    await container.read(automationsProvider.future);

    final result = await container
        .read(automationActionsProvider.notifier)
        .delete('c1');

    expect(result, isA<AutomationWritten>());
    expect(container.read(automationsProvider).requireValue.map((r) => r.id), [
      'c2',
    ]);
  });
}
