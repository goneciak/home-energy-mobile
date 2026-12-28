import 'dart:async';
import 'dart:io' show Platform;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/platform/gi_platform_channel.dart';
import 'package:gi_home/src/features/notifications/domain/push_registration_state.dart';

/// Incoming push message payload abstracted from Firebase Messaging.
@immutable
final class PushMessage {
  const new({this.title, this.body, this.data = const {}});

  final String? title;
  final String? body;
  final Map<String, Object?> data;
}

/// Abstracts Firebase Cloud Messaging and native notification helpers so the
/// app runs safely in tests, demo mode, and builds without Firebase config
/// files (`google-services.json` / `GoogleService-Info.plist`).
abstract interface class PushMessagingBridge {
  PushBridgeStatus get status;
  PushPlatform get platform;
  Stream<String> get onTokenRefresh;
  Stream<PushMessage> get onForegroundMessage;
  Stream<PushMessage> get onMessageOpenedApp;
  Stream<String> get onDeepLink;

  Future<PushBridgeStatus> initialize();
  Future<NotificationPermissionStatus> getPermissionStatus();
  Future<NotificationPermissionStatus> requestPermission();
  Future<String?> getToken();
  Future<void> deleteToken();
  Future<PushMessage?> getInitialMessage();
  Future<String?> takeInitialDeepLink();
  Future<bool> openNotificationSettings();
  Future<void> setBadgeCount(int count);
  Future<void> ensureAndroidChannels({
    required String infoName,
    required String infoDesc,
    required String warningName,
    required String warningDesc,
    required String criticalName,
    required String criticalDesc,
  });
}

/// Production bridge backed by `firebase_core`, `firebase_messaging`, and
/// native platform channels.
final class PlatformPushMessagingBridge implements PushMessagingBridge {
  new();

  final _tokenRefresh = StreamController<String>.broadcast();
  final _foreground = StreamController<PushMessage>.broadcast();
  final _opened = StreamController<PushMessage>.broadcast();
  final _deepLinks = StreamController<String>.broadcast();
  PushBridgeStatus _status = PushBridgeStatus.notConfigured;
  String? _latestToken;
  bool _initialized = false;
  final List<StreamSubscription<Object?>> _subs = [];

  @override
  PushBridgeStatus get status => _status;

  @override
  PushPlatform get platform =>
      Platform.isIOS ? PushPlatform.ios : PushPlatform.android;

  @override
  Stream<String> get onTokenRefresh => _tokenRefresh.stream;

  @override
  Stream<PushMessage> get onForegroundMessage => _foreground.stream;

  @override
  Stream<PushMessage> get onMessageOpenedApp => _opened.stream;

  @override
  Stream<String> get onDeepLink => _deepLinks.stream;

  @override
  Future<PushBridgeStatus> initialize() async {
    if (_initialized) return _status;
    _initialized = true;
    if (Platform.isAndroid) {
      giPlatformChannel.setMethodCallHandler((call) async {
        if (call.method == 'deepLink' && call.arguments is String) {
          _deepLinks.add(call.arguments as String);
        }
      });
    }
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      final messaging = FirebaseMessaging.instance;
      if (Platform.isIOS) {
        // Contract §7: never show an OS banner in the foreground.
        await messaging.setForegroundNotificationPresentationOptions();
      }
      _subs
        ..add(
          messaging.onRegistered.listen((token) {
            _latestToken = token;
            _tokenRefresh.add(token);
          }),
        )
        ..add(
          FirebaseMessaging.onMessage.listen((msg) {
            _foreground.add(_convert(msg));
          }),
        )
        ..add(
          FirebaseMessaging.onMessageOpenedApp.listen((msg) {
            _opened.add(_convert(msg));
          }),
        );
      _status = PushBridgeStatus.ready;
    } on Object {
      // Missing google-services.json / GoogleService-Info.plist or unsupported
      // runtime: keep the app fully functional without crashing.
      _status = PushBridgeStatus.notConfigured;
    }
    return _status;
  }

  @override
  Future<NotificationPermissionStatus> getPermissionStatus() async {
    if (Platform.isAndroid) {
      try {
        final raw = await giPlatformChannel.invokeMethod<String>(
          'notificationPermissionStatus',
        );
        return _mapAndroidPermission(raw);
      } on PlatformException {
        return NotificationPermissionStatus.denied;
      } on MissingPluginException {
        return NotificationPermissionStatus.denied;
      }
    }
    if (_status != PushBridgeStatus.ready) {
      return NotificationPermissionStatus.notDetermined;
    }
    final settings = await FirebaseMessaging.instance.getNotificationSettings();
    return _mapApplePermission(settings.authorizationStatus);
  }

  @override
  Future<NotificationPermissionStatus> requestPermission() async {
    if (Platform.isAndroid) {
      try {
        final raw = await giPlatformChannel.invokeMethod<String>(
          'requestNotificationPermission',
        );
        return _mapAndroidPermission(raw);
      } on PlatformException {
        return NotificationPermissionStatus.denied;
      } on MissingPluginException {
        return NotificationPermissionStatus.denied;
      }
    }
    if (_status != PushBridgeStatus.ready) {
      return NotificationPermissionStatus.notDetermined;
    }
    final settings = await FirebaseMessaging.instance.requestPermission();
    return _mapApplePermission(settings.authorizationStatus);
  }

  @override
  Future<String?> getToken() async {
    if (_status != PushBridgeStatus.ready) return null;
    try {
      if (_latestToken == null) {
        final completer = Completer<String?>();
        final sub = onTokenRefresh.listen((token) {
          if (!completer.isCompleted) completer.complete(token);
        });
        try {
          await FirebaseMessaging.instance.register();
          return _latestToken ??
              await completer.future.timeout(
                const Duration(seconds: 5),
                onTimeout: () => _latestToken,
              );
        } finally {
          await sub.cancel();
        }
      }
      return _latestToken;
    } on Object {
      return null;
    }
  }

  @override
  Future<void> deleteToken() async {
    if (_status != PushBridgeStatus.ready) return;
    try {
      await FirebaseMessaging.instance.unregister();
    } on Object {
      // Best effort during logout.
    }
  }

  @override
  Future<PushMessage?> getInitialMessage() async {
    if (_status != PushBridgeStatus.ready) return null;
    try {
      final msg = await FirebaseMessaging.instance.getInitialMessage();
      return msg == null ? null : _convert(msg);
    } on Object {
      return null;
    }
  }

  @override
  Future<String?> takeInitialDeepLink() async {
    if (!Platform.isAndroid) return null;
    try {
      return await giPlatformChannel.invokeMethod<String>(
        'takeInitialDeepLink',
      );
    } on Object {
      return null;
    }
  }

  @override
  Future<bool> openNotificationSettings() async {
    try {
      if (Platform.isAndroid) {
        return await giPlatformChannel.invokeMethod<bool>(
              'openNotificationSettings',
            ) ??
            false;
      }
      if (Platform.isIOS) {
        return await giNotificationsChannel.invokeMethod<bool>(
              'openNotificationSettings',
            ) ??
            false;
      }
    } on Object {
      return false;
    }
    return false;
  }

  @override
  Future<void> setBadgeCount(int count) async {
    if (!Platform.isIOS) return;
    try {
      await giNotificationsChannel.invokeMethod<void>('setBadgeCount', {
        'count': count < 0 ? 0 : count,
      });
    } on Object {
      // Non-critical.
    }
  }

  @override
  Future<void> ensureAndroidChannels({
    required String infoName,
    required String infoDesc,
    required String warningName,
    required String warningDesc,
    required String criticalName,
    required String criticalDesc,
  }) async {
    if (!Platform.isAndroid) return;
    try {
      await giPlatformChannel.invokeMethod<void>('ensureNotificationChannels', {
        'infoName': infoName,
        'infoDesc': infoDesc,
        'warningName': warningName,
        'warningDesc': warningDesc,
        'criticalName': criticalName,
        'criticalDesc': criticalDesc,
      });
    } on Object {
      // Already created with defaults in MainActivity.onCreate.
    }
  }

  static PushMessage _convert(RemoteMessage message) => PushMessage(
    title: message.notification?.title,
    body: message.notification?.body,
    data: Map<String, Object?>.from(message.data),
  );

  static NotificationPermissionStatus _mapAndroidPermission(String? raw) =>
      switch (raw) {
        'granted' => NotificationPermissionStatus.granted,
        'permanentlyDenied' => NotificationPermissionStatus.permanentlyDenied,
        _ => NotificationPermissionStatus.denied,
      };

  static NotificationPermissionStatus _mapApplePermission(
    AuthorizationStatus status,
  ) => switch (status) {
    AuthorizationStatus.authorized ||
    AuthorizationStatus.provisional => NotificationPermissionStatus.granted,
    AuthorizationStatus.deniedPermanently =>
      NotificationPermissionStatus.permanentlyDenied,
    AuthorizationStatus.denied => NotificationPermissionStatus.denied,
    AuthorizationStatus.notDetermined =>
      NotificationPermissionStatus.notDetermined,
  };
}

/// No-op bridge used in widget tests and unsupported platforms.
final class NoopPushMessagingBridge implements PushMessagingBridge {
  const new({
    this.status = PushBridgeStatus.notConfigured,
    this.platform = PushPlatform.android,
  });

  @override
  final PushBridgeStatus status;
  @override
  final PushPlatform platform;

  @override
  Stream<String> get onTokenRefresh => const Stream.empty();
  @override
  Stream<PushMessage> get onForegroundMessage => const Stream.empty();
  @override
  Stream<PushMessage> get onMessageOpenedApp => const Stream.empty();
  @override
  Stream<String> get onDeepLink => const Stream.empty();

  @override
  Future<PushBridgeStatus> initialize() async => status;
  @override
  Future<NotificationPermissionStatus> getPermissionStatus() async =>
      NotificationPermissionStatus.notDetermined;
  @override
  Future<NotificationPermissionStatus> requestPermission() async =>
      NotificationPermissionStatus.notDetermined;
  @override
  Future<String?> getToken() async => null;
  @override
  Future<void> deleteToken() async {}
  @override
  Future<PushMessage?> getInitialMessage() async => null;
  @override
  Future<String?> takeInitialDeepLink() async => null;
  @override
  Future<bool> openNotificationSettings() async => false;
  @override
  Future<void> setBadgeCount(int count) async {}
  @override
  Future<void> ensureAndroidChannels({
    required String infoName,
    required String infoDesc,
    required String warningName,
    required String warningDesc,
    required String criticalName,
    required String criticalDesc,
  }) async {}
}
