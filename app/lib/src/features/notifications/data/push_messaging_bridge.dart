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

  /// Returns `false` when the token could not be deleted (e.g. offline).
  Future<bool> deleteToken();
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

/// The part of the Firebase SDK the bridge uses, so token handling can be
/// tested without Firebase.
abstract interface class FcmSdk {
  Future<void> initialize({required bool ios});
  Stream<String> get onTokenRefresh;
  Stream<RemoteMessage> get onMessage;
  Stream<RemoteMessage> get onMessageOpenedApp;
  Future<String?> getToken();
  Future<void> deleteToken();
  Future<String?> getApnsToken();
}

/// GI Core sends to FCM registration tokens, so this uses the token API.
/// Registration by Firebase Installation ID (`register()`) is deliberately
/// not enabled: the plugin deprecates the token calls in its favour, but
/// they are the ones that return what the backend needs.
final class FirebaseFcmSdk implements FcmSdk {
  const new();

  @override
  Future<void> initialize({required bool ios}) async {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
    if (ios) {
      // Contract §7: never show an OS banner in the foreground.
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions();
    }
  }

  @override
  Stream<String> get onTokenRefresh {
    // The backend needs registration tokens, see the class comment.
    // ignore: deprecated_member_use
    return FirebaseMessaging.instance.onTokenRefresh;
  }

  @override
  Stream<RemoteMessage> get onMessage => FirebaseMessaging.onMessage;

  @override
  Stream<RemoteMessage> get onMessageOpenedApp =>
      FirebaseMessaging.onMessageOpenedApp;

  @override
  // The backend needs registration tokens, see the class comment.
  // ignore: deprecated_member_use
  Future<String?> getToken() => FirebaseMessaging.instance.getToken();

  @override
  // The backend needs registration tokens, see the class comment.
  // ignore: deprecated_member_use
  Future<void> deleteToken() => FirebaseMessaging.instance.deleteToken();

  @override
  Future<String?> getApnsToken() => FirebaseMessaging.instance.getAPNSToken();
}

/// Production bridge backed by `firebase_core`, `firebase_messaging`, and
/// native platform channels.
final class PlatformPushMessagingBridge implements PushMessagingBridge {
  new({
    this._sdk = const FirebaseFcmSdk(),
    PushPlatform? platform,
    this._apnsAttempts = 10,
    this._apnsRetryDelay = const Duration(milliseconds: 500),
  }) : platform =
           platform ??
           (Platform.isIOS ? PushPlatform.ios : PushPlatform.android);

  final FcmSdk _sdk;
  final int _apnsAttempts;
  final Duration _apnsRetryDelay;

  final _tokenRefresh = StreamController<String>.broadcast();
  final _foreground = StreamController<PushMessage>.broadcast();
  final _opened = StreamController<PushMessage>.broadcast();
  final _deepLinks = StreamController<String>.broadcast();
  PushBridgeStatus _status = PushBridgeStatus.notConfigured;
  Future<PushBridgeStatus>? _initialization;
  final List<StreamSubscription<Object?>> _subs = [];

  @override
  PushBridgeStatus get status => _status;

  @override
  final PushPlatform platform;

  bool get _isIOS => platform == PushPlatform.ios;
  bool get _isAndroid => platform == PushPlatform.android;

  @override
  Stream<String> get onTokenRefresh => _tokenRefresh.stream;

  @override
  Stream<PushMessage> get onForegroundMessage => _foreground.stream;

  @override
  Stream<PushMessage> get onMessageOpenedApp => _opened.stream;

  @override
  Stream<String> get onDeepLink => _deepLinks.stream;

  @override
  Future<PushBridgeStatus> initialize() => _initialization ??= _initialize();

  Future<PushBridgeStatus> _initialize() async {
    if (_isAndroid) {
      giPlatformChannel.setMethodCallHandler((call) async {
        if (call.method == 'deepLink' && call.arguments is String) {
          _deepLinks.add(call.arguments as String);
        }
      });
    }
    try {
      await _sdk.initialize(ios: _isIOS);
      _subs
        ..add(_sdk.onTokenRefresh.listen(_tokenRefresh.add))
        ..add(_sdk.onMessage.listen((msg) => _foreground.add(_convert(msg))))
        ..add(
          _sdk.onMessageOpenedApp.listen((msg) => _opened.add(_convert(msg))),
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
    if (_isAndroid) {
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
    if (_isAndroid) {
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
      // iOS issues no FCM token before APNs has delivered its own.
      if (_isIOS && !await _waitForApnsToken()) return null;
      return await _sdk.getToken();
    } on Object {
      return null;
    }
  }

  Future<bool> _waitForApnsToken() async {
    for (var attempt = 1; attempt <= _apnsAttempts; attempt++) {
      if (await _sdk.getApnsToken() != null) return true;
      if (attempt < _apnsAttempts) {
        await Future<void>.delayed(_apnsRetryDelay);
      }
    }
    return false;
  }

  @override
  Future<bool> deleteToken() async {
    // Without Firebase there is no token to delete.
    if (_status != PushBridgeStatus.ready) return true;
    try {
      await _sdk.deleteToken();
      return true;
    } on Object {
      return false;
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
    if (!_isAndroid) return null;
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
      if (_isAndroid) {
        return await giPlatformChannel.invokeMethod<bool>(
              'openNotificationSettings',
            ) ??
            false;
      }
      if (_isIOS) {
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
    if (!_isIOS) return;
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
    if (!_isAndroid) return;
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
        'notDetermined' => NotificationPermissionStatus.notDetermined,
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
  Future<bool> deleteToken() async => true;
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
