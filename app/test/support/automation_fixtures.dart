import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';

import 'package:gi_home/src/features/homes/domain/home_context.dart';

import 'fake_core_adapter.dart';
import 'golden.dart';
import 'home_access.dart';

CurrentUser automationTestUser(UserRole role) => CurrentUser(
  id: 'u1',
  email: 'a@gihome.test',
  firstName: 'Anna',
  mustChangePassword: false,
  role: role,
);

/// One rule as `GET /automations` sends it.
Map<String, Object?> ruleJson({
  required String id,
  String name = 'Pompa przy gorącym zasilaniu',
  bool enabled = true,
  Map<String, Object?>? trigger,
  List<Object?>? actions,
  String? lastTriggeredAt,
  String? lastError,
  List<Object?> executions = const [],
}) => {
  'id': id,
  'name': name,
  'enabled': enabled,
  'trigger':
      trigger ??
      {
        'type': 'numeric_threshold',
        'roleCode': 'supply',
        'operator': 'gte',
        'threshold': 60,
      },
  'conditions': [
    {
      'type': 'entity_compare',
      'roleCode': 'circulation_pump',
      'operator': 'eq',
      'value': false,
    },
  ],
  'actions':
      actions ??
      [
        {'type': 'set_switch', 'roleCode': 'circulation_pump', 'state': true},
      ],
  'cooldownSeconds': 300,
  'lastTriggeredAt': lastTriggeredAt,
  'lastError': lastError,
  'createdById': 'u1',
  'createdAt': '2026-11-10T09:00:00.000Z',
  'updatedAt': '2026-11-10T09:00:00.000Z',
  'executions': executions,
};

Map<String, Object?> executionJson({
  required String id,
  String status = 'SUCCEEDED',
  String? errorCode,
  String startedAt = '2026-11-18T07:00:00.000Z',
}) => {
  'id': id,
  'ruleId': 'c1',
  'status': status,
  'triggerData': <String, Object?>{},
  'actionData': null,
  'errorCode': errorCode,
  'startedAt': startedAt,
  'finishedAt': startedAt,
};

/// A GI Core that serves the automation endpoints from [rules], and
/// remembers what it was asked.
final class AutomationsCore {
  new(this.rules) {
    adapter = FakeCoreAdapter({
      'POST /api/v1/auth/login': (_) => jsonReply(
        {'accessToken': 'access', 'expiresIn': 900, 'user': ownerUser},
        headers: {
          'set-cookie': [testSetCookie],
        },
      ),
      'GET /api/v1/automations': (_) async {
        if (listFailure) {
          return jsonReply(errorEnvelope(500, 'HTTP_500'), status: 500);
        }
        return jsonReply(rules);
      },
    });
    adapter.routes.addAll({
      for (final rule in rules) ..._ruleRoutes(rule['id']! as String),
    });
  }

  final List<Map<String, Object?>> rules;
  late final FakeCoreAdapter adapter;

  /// `GET /automations` answers 500 while set.
  bool listFailure = false;

  /// Held writes: complete it to let the `PATCH` or `DELETE` answer.
  Completer<void>? hold;

  /// HTTP status and code of the next write, instead of success.
  (int, String)? writeFailure;

  Map<String, MockHandler> _ruleRoutes(String id) => {
    'PATCH /api/v1/automations/$id/enabled': (request) async {
      await hold?.future;
      if (writeFailure case (final status, final code)) {
        return jsonReply(errorEnvelope(status, code), status: status);
      }
      final rule = rules.firstWhere((r) => r['id'] == id);
      rule['enabled'] = (request.data as Map<String, Object?>)['enabled'];
      rule['lastError'] = null;
      return jsonReply({...rule}..remove('executions'));
    },
    'DELETE /api/v1/automations/$id': (_) async {
      await hold?.future;
      if (writeFailure case (final status, final code)) {
        return jsonReply(errorEnvelope(status, code), status: status);
      }
      rules.removeWhere((r) => r['id'] == id);
      return jsonReply({'deleted': true});
    },
  };

  Iterable<String> get automationCalls =>
      adapter.requestedRoutes.where((route) => route.contains('/automations'));

  Future<GiCoreClient> client() async {
    final client = GiCoreClient.create(
      address: ApplianceAddress.parse('http://gi-home.local'),
      vault: InMemoryTokenVault(),
      clientInfo: const ClientInfo(appVersion: '0.1.0', platform: 'test'),
      httpClientAdapter: adapter,
      retryBackoff: (_) => Duration.zero,
    );
    await client.login(email: 'a@gihome.test', password: 'Secret123');
    // A client takes a homeId only once its GI Core is proven to have homes;
    // what the app does with them is set by the overrides.
    adapter.routes['GET /api/v1/homes'] = (_) => jsonReply(<Object?>[]);
    await client.homes();
    adapter.requests.clear();
    return client;
  }

  /// A GI Core without homes, unless [homes] says otherwise.
  List<Override> overrides(
    GiCoreClient client,
    UserRole role, {
    HomeContext homes = const HomeContext.unsupported(),
  }) => [
    homesOverride(homes),
    giCoreClientProvider.overrideWithValue(client),
    currentUserProvider.overrideWithValue(automationTestUser(role)),
    clockProvider.overrideWithValue(() => goldenNow),
  ];
}
