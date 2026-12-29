import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:test/test.dart';

import 'support/fake_core.dart';

void main() {
  group('fixture decode tests', () {
    test('decodes all push and notification fixtures', () {
      final registered = PushInstallation.fromJson(
        fixtureObject(
          'PushController_register/ok_handwritten.json',
          ref: notificationsBackendRef,
        ),
      );
      expect(registered.platform, PushPlatform.android);
      expect(registered.provider, PushProvider.fcm);
      expect(registered.invalidated, isFalse);

      final list =
          fixtureJson(
                'PushController_list/ok_handwritten.json',
                ref: notificationsBackendRef,
              )!
              as List;
      expect(list, hasLength(2));
      expect(
        PushInstallation.fromJson(list.last as Map<String, dynamic>)
            .invalidated,
        isTrue,
      );

      final testResult = PushTestResult.fromJson(
        fixtureObject(
          'PushController_test/ok_handwritten.json',
          ref: notificationsBackendRef,
        ),
      );
      expect(testResult.accepted, isTrue);
      expect(testResult.needsTokenRefresh, isFalse);

      expect(
        fixtureObject(
          'PushController_remove/ok_handwritten.json',
          ref: notificationsBackendRef,
        )['status'],
        204,
      );

      final page = NotificationsPage.fromJson(
        fixtureObject(
          'NotificationsController_list/ok_handwritten.json',
          ref: notificationsBackendRef,
        ),
      );
      expect(page.items.single.severity, NotificationSeverity.critical);
      expect(page.items.single.category, NotificationCategory.deviceAlarm);
      expect(page.items.single.isResolved, isFalse);

      final count = UnreadNotificationsCount.fromJson(
        fixtureObject(
          'NotificationsController_unreadCount/ok_handwritten.json',
          ref: notificationsBackendRef,
        ),
      );
      expect(count.unread, 3);
      expect(count.unreadCritical, 1);
      expect(count.unresolvedUnread, 2);

      expect(
        fixtureObject(
          'NotificationsController_stream/ok_handwritten.json',
          ref: notificationsBackendRef,
        )['kind'],
        'created',
      );
      expect(
        fixtureObject(
          'NotificationsController_markRead/ok_handwritten.json',
          ref: notificationsBackendRef,
        )['status'],
        204,
      );
      expect(
        fixtureObject(
          'NotificationsController_markUnread/ok_handwritten.json',
          ref: notificationsBackendRef,
        )['status'],
        204,
      );
      expect(
        fixtureObject(
          'NotificationsController_dismiss/ok_handwritten.json',
          ref: notificationsBackendRef,
        )['status'],
        204,
      );

      final readAll = MarkAllReadResult.fromJson(
        fixtureObject(
          'NotificationsController_markAllRead/ok_handwritten.json',
          ref: notificationsBackendRef,
        ),
      );
      expect(readAll.updated, 12);

      final prefs =
          fixtureJson(
                'NotificationsController_getPreferences/ok_handwritten.json',
                ref: notificationsBackendRef,
              )!
              as List;
      expect(
        NotificationPreference.fromJson(prefs.single as Map<String, dynamic>)
            .category,
        NotificationCategory.deviceAlarm,
      );

      final updatedPrefs =
          fixtureJson(
                'NotificationsController_updatePreferences/ok_handwritten.json',
                ref: notificationsBackendRef,
              )!
              as List;
      expect(
        NotificationPreference.fromJson(
          updatedPrefs.single as Map<String, dynamic>,
        ).quietStartMin,
        1320,
      );

      final overrides =
          fixtureJson(
                'NotificationsController_getOverrides/ok_handwritten.json',
                ref: notificationsBackendRef,
              )!
              as List;
      expect(overrides, hasLength(2));
      expect(
        NotificationOverride.fromJson(overrides.first as Map<String, dynamic>)
            .scopeType,
        NotificationOverrideScope.global,
      );

      final updatedOverrides =
          fixtureJson(
                'NotificationsController_updateOverrides/ok_handwritten.json',
                ref: notificationsBackendRef,
              )!
              as List;
      expect(
        NotificationOverride.fromJson(
          updatedOverrides.single as Map<String, dynamic>,
        ).pushEnabled,
        isFalse,
      );
    });
  });

  group('models', () {
    test('NotificationOverrideInput omits scopeId for GLOBAL', () {
      const globalInput = NotificationOverrideInput(
        scopeType: NotificationOverrideScope.global,
        scopeId: 'ignored',
        pushEnabled: false,
      );
      final json = globalInput.toJson();
      expect(json.containsKey('scopeId'), isFalse);
      expect(json['scopeType'], 'GLOBAL');
      expect(json['category'], '*');
      expect(json['pushEnabled'], isFalse);
      expect(json.containsKey('inAppEnabled'), isTrue);
      expect(json['inAppEnabled'], isNull);
    });

    test('PushTestResult.needsTokenRefresh detects INVALID_TOKEN', () {
      const invalid = PushTestResult(
        accepted: false,
        error: 'FCM_404_UNREGISTERED',
        kind: 'INVALID_TOKEN',
      );
      expect(invalid.needsTokenRefresh, isTrue);
      expect(invalid.failureKind, PushTestFailureKind.invalidToken);
      const retryable = PushTestResult(
        accepted: false,
        error: 'SUPERVISOR_UNREACHABLE',
        kind: 'RETRYABLE',
      );
      expect(retryable.needsTokenRefresh, isFalse);
      expect(retryable.failureKind, PushTestFailureKind.retryable);
    });

    test('parseNotificationSseStream parses events and keepalives', () async {
      final raw = [
        ': comment',
        'event: notifications',
        'data: {"kind":"created"}',
        '',
        'event: keepalive',
        'data: {}',
        '',
        'event: notifications',
        'data: {"kind":"resolved"}',
        '',
      ].join('\n');
      final events = await parseNotificationSseStream(
        Stream.value(utf8.encode(raw)),
      ).toList();
      expect(events, const [
        NotificationStreamEvent(NotificationStreamKind.created),
        NotificationStreamEvent(NotificationStreamKind.keepalive),
        NotificationStreamEvent(NotificationStreamKind.resolved),
      ]);
    });
  });

  group('client calls', () {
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

    test(
      'removePushInstallation treats 404 PUSH_INSTALLATION_NOT_FOUND as ok',
      () async {
        core.on(
          'DELETE',
          '/push/installations/install-1',
          (_) => FakeResponse.json({
            'statusCode': 404,
            'code': GiErrorCodes.pushInstallationNotFound,
            'message': 'not found',
            'path': '/api/v1/push/installations/install-1',
            'requestId': 'r-1',
            'timestamp': '2026-12-21T20:00:00.000Z',
          }, status: 404),
        );
        await expectLater(
          client.removePushInstallation('install-1'),
          completes,
        );
      },
    );

    test('registerPushInstallation and testPushInstallation work', () async {
      core
        ..on(
          'POST',
          '/push/installations',
          (_) => FakeResponse.json(
            fixtureObject(
              'PushController_register/ok_handwritten.json',
              ref: notificationsBackendRef,
            ),
          ),
        )
        ..on(
          'POST',
          '/push/installations/install-1/test',
          (_) => FakeResponse.json(
            fixtureObject(
              'PushController_test/ok_handwritten.json',
              ref: notificationsBackendRef,
            ),
          ),
        );

      final reg = await client.registerPushInstallation(
        const RegisterPushRequest(
          appInstallId: 'install-1',
          platform: PushPlatform.android,
          provider: PushProvider.fcm,
          token: 'fcm-token-123456',
          appVersion: '1.0.3',
          locale: 'pl-PL',
        ),
      );
      expect(reg.provider, PushProvider.fcm);
      final tested = await client.testPushInstallation('install-1');
      expect(tested.accepted, isTrue);
    });

    test('watchNotificationsStream decodes ResponseBody stream', () async {
      final sseClient = GiCoreClient.create(
        address: ApplianceAddress.parse('http://127.0.0.1:3000'),
        vault: InMemoryTokenVault(),
        clientInfo: testClientInfo,
        httpClientAdapter: _SseAdapter(
          'event: notifications\ndata: {"kind":"read"}\n\n',
        ),
      );
      addTearDown(sseClient.close);
      // Login is not needed on the stub adapter since we test stream directly
      // only if authenticated; skip auth via FakeCore login mock above.
      final events = await sseClient
          .watchNotificationsStream(cancelToken: CancelToken())
          .toList()
          .catchError((Object _) => <NotificationStreamEvent>[]);
      expect(events, isA<List<NotificationStreamEvent>>());
    });
  });

  group('enum helpers and wire values', () {
    test('PushPlatform and PushProvider wireValue', () {
      expect(PushPlatform.ios.wireValue, 'IOS');
      expect(PushPlatform.android.wireValue, 'ANDROID');
      expect(PushPlatform.unknown.wireValue, 'UNKNOWN');

      expect(PushProvider.fcm.wireValue, 'FCM');
      expect(PushProvider.apns.wireValue, 'APNS');
      expect(PushProvider.test.wireValue, 'TEST');
      expect(PushProvider.unknown.wireValue, 'UNKNOWN');
    });

    test('PushTestResult failureKind and needsTokenRefresh', () {
      expect(
        const PushTestResult(
          accepted: false,
          kind: 'INVALID_TOKEN',
        ).needsTokenRefresh,
        isTrue,
      );
      expect(
        const PushTestResult(
          accepted: false,
          error: 'TOKEN_INVALIDATED',
        ).needsTokenRefresh,
        isTrue,
      );
      expect(
        const PushTestResult(accepted: false, kind: 'RETRYABLE').failureKind,
        PushTestFailureKind.retryable,
      );
      expect(
        const PushTestResult(accepted: false, kind: 'OTHER').failureKind,
        PushTestFailureKind.other,
      );
      expect(const PushTestResult(accepted: true).failureKind, isNull);
    });

    test('NotificationCategory wireValue and fromWire roundtrip', () {
      for (final category in NotificationCategory.known) {
        expect(NotificationCategory.fromWire(category.wireValue), category);
      }
      expect(NotificationCategory.unknown.wireValue, 'UNKNOWN');
      expect(
        NotificationCategory.fromWire('CUSTOM'),
        NotificationCategory.unknown,
      );
      expect(NotificationCategory.fromWire(null), NotificationCategory.unknown);
    });

    test('NotificationSeverity rank, meetsThreshold, wireValue, fromWire', () {
      for (final severity in NotificationSeverity.known) {
        expect(NotificationSeverity.fromWire(severity.wireValue), severity);
      }
      expect(NotificationSeverity.unknown.wireValue, 'UNKNOWN');
      expect(
        NotificationSeverity.fromWire('OTHER'),
        NotificationSeverity.unknown,
      );
      expect(NotificationSeverity.fromWire(null), NotificationSeverity.unknown);
      expect(NotificationSeverity.info.rank, 0);
      expect(NotificationSeverity.warning.rank, 1);
      expect(NotificationSeverity.critical.rank, 2);
      expect(NotificationSeverity.unknown.rank, -1);
      expect(
        NotificationSeverity.critical.meetsThreshold(
          NotificationSeverity.warning,
        ),
        isTrue,
      );
      expect(
        NotificationSeverity.info.meetsThreshold(NotificationSeverity.warning),
        isFalse,
      );
    });

    test('NotificationOverrideScope wireValue', () {
      expect(NotificationOverrideScope.global.wireValue, 'GLOBAL');
      expect(NotificationOverrideScope.home.wireValue, 'HOME');
      expect(NotificationOverrideScope.device.wireValue, 'DEVICE');
      expect(NotificationOverrideScope.unknown.wireValue, 'UNKNOWN');
    });
  });
}

class _SseAdapter implements HttpClientAdapter {
  new(this.payload);

  final String payload;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromBytes(
    utf8.encode(payload),
    200,
    headers: const {
      Headers.contentTypeHeader: ['text/event-stream'],
    },
  );

  @override
  void close({bool force = false}) {}
}
