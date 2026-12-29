import 'package:flutter/services.dart';

/// The app's own method channel, served by `MainActivity.kt` on Android
/// (plan §9.4). iOS does not implement it.
///
/// Methods:
/// * `sdkInt` → the Android API level (`Build.VERSION.SDK_INT`);
/// * `openAppSettings` → opens the app's page in the system settings
///   (`Settings.ACTION_APPLICATION_DETAILS_SETTINGS`), `true` if it opened;
/// * `requestNearbyWifiDevices` → asks for `NEARBY_WIFI_DEVICES` and answers
///   `granted`, `denied` or `permanentlyDenied`;
/// * `acquireMulticastLock` / `releaseMulticastLock` → hold or drop Android's
///   Wi-Fi multicast lock, which the multicast DNS fallback needs to receive
///   answers (`true` if the lock is held).
/// * `ensureNotificationChannels` → creates or updates the Android 8+
///   notification channels (`gi_info`, `gi_warning`, `gi_critical`);
/// * `notificationPermissionStatus` / `requestNotificationPermission` → checks
///   or requests notification permission (`granted`, `denied`,
///   `permanentlyDenied`);
/// * `openNotificationSettings` → opens the app notification settings page;
/// * `takeInitialDeepLink` → returns and clears a `gihome://` intent URI.
const giPlatformChannel = MethodChannel('pl.gihome.gi_home/platform');

/// Native iOS notification helper channel served by `AppDelegate.swift`.
const giNotificationsChannel = MethodChannel('gi_home/notifications');
