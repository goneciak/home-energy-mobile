import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/platform/gi_platform_channel.dart';
import 'package:gi_home/src/features/notifications/data/push_messaging_bridge.dart';
import 'package:gi_home/src/features/notifications/domain/push_registration_state.dart';

final class _FakeSdk implements FcmSdk {
  int tokens = 0;
  int apnsCalls = 0;
  int apnsReadyAfter = 0;
  bool failDelete = false;
  final refresh = StreamController<String>.broadcast();

  @override
  Future<void> initialize({required bool ios}) async {}
  @override
  Stream<String> get onTokenRefresh => refresh.stream;
  @override
  Stream<RemoteMessage> get onMessage => const Stream.empty();
  @override
  Stream<RemoteMessage> get onMessageOpenedApp => const Stream.empty();
  @override
  Future<String?> getToken() async => 'fcm-${++tokens}';
  @override
  Future<void> deleteToken() async {
    if (failDelete) throw StateError('offline');
  }

  @override
  Future<String?> getApnsToken() async =>
      ++apnsCalls > apnsReadyAfter ? 'apns' : null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  PlatformPushMessagingBridge bridge(
    _FakeSdk sdk, {
    PushPlatform platform = PushPlatform.android,
  }) => PlatformPushMessagingBridge(
    sdk: sdk,
    platform: platform,
    apnsAttempts: 3,
    apnsRetryDelay: Duration.zero,
  );

  test('returns the FCM token and asks Firebase every time', () async {
    final sdk = _FakeSdk();
    final subject = bridge(sdk);
    expect(await subject.initialize(), PushBridgeStatus.ready);
    expect(await subject.getToken(), 'fcm-1');
    expect(await subject.deleteToken(), isTrue);
    expect(await subject.getToken(), 'fcm-2');
  });

  test('forwards token refreshes', () async {
    final sdk = _FakeSdk();
    final subject = bridge(sdk);
    await subject.initialize();
    final next = subject.onTokenRefresh.first;
    sdk.refresh.add('rotated');
    expect(await next, 'rotated');
  });

  test('reports a failed token deletion', () async {
    final sdk = _FakeSdk()..failDelete = true;
    final subject = bridge(sdk);
    await subject.initialize();
    expect(await subject.deleteToken(), isFalse);
  });

  test('waits for the APNs token on iOS', () async {
    final sdk = _FakeSdk()..apnsReadyAfter = 2;
    final subject = bridge(sdk, platform: PushPlatform.ios);
    await subject.initialize();
    expect(await subject.getToken(), 'fcm-1');
    expect(sdk.apnsCalls, 3);
  });

  test('gives up when no APNs token arrives', () async {
    final sdk = _FakeSdk()..apnsReadyAfter = 100;
    final subject = bridge(sdk, platform: PushPlatform.ios);
    await subject.initialize();
    expect(await subject.getToken(), isNull);
    expect(sdk.apnsCalls, 3);
    expect(sdk.tokens, 0);
  });

  test('keeps notDetermined from the Android channel', () async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      giPlatformChannel,
      (call) async => 'notDetermined',
    );
    addTearDown(
      () => messenger.setMockMethodCallHandler(giPlatformChannel, null),
    );
    expect(
      await bridge(_FakeSdk()).getPermissionStatus(),
      NotificationPermissionStatus.notDetermined,
    );
  });
}
