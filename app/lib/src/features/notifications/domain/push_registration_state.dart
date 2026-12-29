import 'package:meta/meta.dart';

/// OS notification permission status.
enum NotificationPermissionStatus {
  granted,
  denied,
  permanentlyDenied,
  notDetermined,
}

/// Availability of the Firebase Cloud Messaging SDK in the current build.
enum PushBridgeStatus { ready, notConfigured, unavailable }

/// Server-side registration state for this phone's `appInstallId`.
enum PushSyncStatus {
  unregistered,
  registering,
  registered,
  invalidated,
  pendingRetry,
  routeAbsent,
  failed,
}

/// Snapshot of this phone's push notification setup, shown in
/// Notification Settings.
@immutable
final class PushRegistrationState {
  const new({
    this.bridgeStatus = PushBridgeStatus.notConfigured,
    this.permission = NotificationPermissionStatus.notDetermined,
    this.syncStatus = PushSyncStatus.unregistered,
    this.appInstallId,
    this.lastSyncedAt,
    this.lastError,
  });

  final PushBridgeStatus bridgeStatus;
  final NotificationPermissionStatus permission;
  final PushSyncStatus syncStatus;
  final String? appInstallId;
  final DateTime? lastSyncedAt;
  final String? lastError;

  bool get isPermissionGranted =>
      permission == NotificationPermissionStatus.granted;

  bool get isSystemDisabled =>
      permission == NotificationPermissionStatus.denied ||
      permission == NotificationPermissionStatus.permanentlyDenied;

  PushRegistrationState copyWith({
    PushBridgeStatus? bridgeStatus,
    NotificationPermissionStatus? permission,
    PushSyncStatus? syncStatus,
    String? appInstallId,
    DateTime? lastSyncedAt,
    String? lastError,
    bool clearError = false,
  }) => PushRegistrationState(
    bridgeStatus: bridgeStatus ?? this.bridgeStatus,
    permission: permission ?? this.permission,
    syncStatus: syncStatus ?? this.syncStatus,
    appInstallId: appInstallId ?? this.appInstallId,
    lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    lastError: clearError ? null : (lastError ?? this.lastError),
  );
}
