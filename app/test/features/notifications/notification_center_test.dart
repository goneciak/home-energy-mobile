import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/attention/presentation/attention_screen.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/notifications/application/notifications_providers.dart';
import 'package:gi_home/src/features/notifications/application/push_providers.dart';
import 'package:gi_home/src/features/notifications/data/push_messaging_bridge.dart';
import 'package:gi_home/src/features/notifications/presentation/notification_settings_screen.dart';
import 'package:gi_home/src/features/notifications/presentation/notifications_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_core_adapter.dart';
import '../../support/home_access.dart';
import '../../support/test_app.dart';

const _list = 'GET /api/v1/notifications';
const _count = 'GET /api/v1/notifications/unread-count';
const _prefs = 'GET /api/v1/notifications/preferences';
const _overrides = 'GET /api/v1/notifications/overrides';
const _readAll = 'POST /api/v1/notifications/read-all';

Map<String, Object?> _item(String id, {bool read = false}) => {
  'id': id,
  'category': 'SYSTEM_UPDATE',
  'severity': 'INFO',
  'source': 'SYSTEM',
  'type': 'custom.$id',
  'title': 'Title $id',
  'body': '',
  'firstOccurredAt': '2026-12-21T19:58:00.000Z',
  'lastOccurredAt': '2026-12-21T19:58:00.000Z',
  'read': read,
};

void main() {
  late FakeCoreAdapter core;
  late GiCoreClient client;
  var unread = 1;

  /// 30 items on the first page, `n30` on the second.
  Object? page(String? cursor) => cursor == null
      ? {
          'items': [for (var i = 0; i < 30; i++) _item('n$i')],
          'nextCursor': 'n29',
        }
      : {
          'items': [_item('n30')],
          'nextCursor': null,
        };

  setUp(() async {
    unread = 1;
    core = FakeCoreAdapter({
      'POST /api/v1/auth/login': (_) => jsonReply(
        {'accessToken': 'access-1', 'expiresIn': 900, 'user': ownerUser},
        headers: {
          'set-cookie': [testSetCookie],
        },
      ),
      _list: (r) => jsonReply(page(r.uri.queryParameters['cursor'])),
      _count: (_) => jsonReply({
        'unread': unread,
        'unreadCritical': 0,
        'unresolvedUnread': 0,
      }),
      _prefs: (_) => jsonReply(<Object>[]),
      _overrides: (_) => jsonReply(<Object>[]),
      _readAll: (_) => jsonReply({'updated': 1}),
    });
    client = GiCoreClient.create(
      address: ApplianceAddress.parse('http://gi-home.local'),
      vault: InMemoryTokenVault(),
      clientInfo: const ClientInfo(appVersion: '0.1.0', platform: 'test'),
      httpClientAdapter: core,
      retryBackoff: (_) => Duration.zero,
    );
    await client.login(email: 'a@gihome.test', password: 'Secret123');
    core.requests.clear();
  });

  tearDown(() => client.close());

  Future<ProviderContainer> pump(
    WidgetTester tester,
    Widget screen, {
    DateTime? now,
  }) async {
    tester.view.physicalSize = const Size(1200, 12000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final prefs = await tester.runAsync(inMemoryPreferences);
    await tester.pumpWidget(
      testScreen(
        screen,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs!),
          giCoreClientProvider.overrideWithValue(client),
          currentUserProvider.overrideWithValue(
            const CurrentUser(
              id: 'u1',
              email: 'a@gihome.test',
              firstName: 'Anna',
              mustChangePassword: false,
              role: UserRole.owner,
            ),
          ),
          homesOverride(activeHome(HomeRole.owner)),
          pushMessagingBridgeProvider.overrideWithValue(
            const NoopPushMessagingBridge(),
          ),
          if (now != null) clockProvider.overrideWithValue(() => now),
        ],
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
  }

  Iterable<Map<String, String>> queries(String route) => [
    for (final r in core.requests)
      if ('${r.method} ${r.uri.path}' == route) r.uri.queryParameters,
  ];

  testWidgets('the history and mark-all cover every home', (tester) async {
    await pump(tester, const NotificationsScreen());
    await tester.tap(find.byKey(const ValueKey('notif-mark-all-read')));
    await tester.pumpAndSettle();

    expect(queries(_list), isNotEmpty);
    expect(queries(_list).any((q) => q.containsKey('homeId')), isFalse);
    expect(queries(_readAll).single, isEmpty);
  });

  testWidgets('a refetch keeps the loaded pages on screen', (tester) async {
    final container = await pump(tester, const NotificationsScreen());
    final scrollable = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Załaduj więcej'),
      500,
      scrollable: scrollable,
    );
    await tester.tap(find.text('Załaduj więcej'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Title n30'),
      200,
      scrollable: scrollable,
    );
    expect(find.text('Title n30'), findsOneWidget);

    container.read(notificationsRefreshSignalProvider.notifier).bump();
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('Title n30'), findsOneWidget);
  });

  testWidgets('a changed unread count refetches the open history', (
    tester,
  ) async {
    final container = await pump(tester, const NotificationsScreen());
    final before = queries(_list).length;
    unread = 2;
    unawaited(
      container.read(unreadNotificationsCountProvider.notifier).refresh(),
    );
    await tester.pumpAndSettle();
    expect(queries(_list).length, greaterThan(before));
  });

  testWidgets('a write that fails offline is reported', (tester) async {
    await pump(tester, const NotificationsScreen());
    core.routes.remove(_readAll);
    await tester.tap(find.byKey(const ValueKey('notif-mark-all-read')));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('a detail link opens a notification of a later page', (
    tester,
  ) async {
    await pump(tester, const NotificationsScreen(initialNotificationId: 'n30'));
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('custom.n30'), findsOneWidget);
  });

  testWidgets('a detail link to a missing notification says so', (
    tester,
  ) async {
    await pump(
      tester,
      const NotificationsScreen(initialNotificationId: 'gone'),
    );
    expect(
      find.text('To powiadomienie nie jest już dostępne.'),
      findsOneWidget,
    );
  });

  testWidgets('settings that failed to load cannot be changed', (tester) async {
    core.routes.remove(_overrides);
    core.routes[_overrides] = (_) =>
        jsonReply(errorEnvelope(500, 'INTERNAL_ERROR'), status: 500);
    await pump(tester, const NotificationSettingsScreen());

    final push = tester.widget<DropdownButton<bool?>>(
      find.byType(DropdownButton<bool?>).first,
    );
    expect(push.onChanged, isNull);
    core.routes[_overrides] = (_) => jsonReply(<Object>[]);
    await tester.tap(find.byKey(const ValueKey('notif-settings-retry')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<DropdownButton<bool?>>(
            find.byType(DropdownButton<bool?>).first,
          )
          .onChanged,
      isNotNull,
    );
  });

  testWidgets('saved quiet hours are shown and editable', (tester) async {
    core.routes[_prefs] = (_) => jsonReply([
      {
        'category': 'SYSTEM',
        'inAppEnabled': true,
        'pushEnabled': true,
        'minSeverity': 'INFO',
        'quietStartMin': 1380,
        'quietEndMin': 420,
        'utcOffsetMin': 60,
      },
    ]);
    await pump(tester, const NotificationSettingsScreen());
    await tester.tap(find.text('System'));
    await tester.pumpAndSettle();

    expect(find.text('23:00'), findsOneWidget);
    expect(find.text('07:00'), findsOneWidget);
    expect(find.text('Godziny ciszy'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('notif-quiet-start-system')));
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsOneWidget);
  });

  testWidgets('test push waits for this phone to be registered', (
    tester,
  ) async {
    await pump(tester, const NotificationSettingsScreen());
    final tile = tester.widget<ListTile>(
      find.byKey(const ValueKey('notif-send-test')),
    );
    expect(tile.enabled, isFalse);
  });

  test('a stored quiet-hours offset is re-sent when it differs', () async {
    core.routes[_prefs] = (_) => jsonReply([
      {
        'category': 'SYSTEM',
        'inAppEnabled': true,
        'pushEnabled': true,
        'minSeverity': 'INFO',
        'quietStartMin': 1320,
        'quietEndMin': 360,
        'utcOffsetMin': 120,
      },
    ]);
    const put = 'PUT /api/v1/notifications/preferences';
    core.routes[put] = (_) => jsonReply(<Object>[]);
    final container = ProviderContainer(
      overrides: [
        giCoreClientProvider.overrideWithValue(client),
        currentUserProvider.overrideWithValue(
          const CurrentUser(
            id: 'u1',
            email: 'a@gihome.test',
            firstName: 'Anna',
            mustChangePassword: false,
            role: UserRole.owner,
          ),
        ),
        // A UTC time: offset zero.
        clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 21)),
      ],
    );
    addTearDown(container.dispose);

    await container.read(quietHoursOffsetSyncProvider)();

    final sent = core.requests.lastWhere((r) => r.method == 'PUT');
    expect(sent.data, {
      'items': [
        {'category': 'SYSTEM', 'utcOffsetMin': 0},
      ],
    });
  });

  testWidgets('the unread count sits on the history entry point', (
    tester,
  ) async {
    unread = 3;
    await pump(tester, const AttentionScreen());
    expect(find.byKey(const ValueKey('history-unread-badge')), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });
}
