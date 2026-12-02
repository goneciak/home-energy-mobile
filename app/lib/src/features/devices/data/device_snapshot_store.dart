import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/data/fetched.dart';
import 'package:gi_home/src/core/data/scope_key.dart';
import 'package:meta/meta.dart';

/// The last good `GET /devices` list of one user of one appliance, kept
/// across restarts (plan §8.3, G1, G3): a cold start without a connection
/// shows it read-only, with its age.
@immutable
final class DeviceSnapshot {
  const new({required this.userId, required this.devices});

  /// Throws [FormatException] (or a type error) for anything else.
  factory fromJson(Map<String, Object?> json) {
    if (json['v'] != _version) throw const FormatException('version');
    return DeviceSnapshot(
      userId: json['userId']! as String,
      devices: Fetched(
        List.unmodifiable([
          for (final device in json['devices']! as List<Object?>)
            DeviceListItem.fromJson(device! as Map<String, Object?>),
        ]),
        DateTime.parse(json['savedAt']! as String).toLocal(),
      ),
    );
  }

  final String userId;

  /// The list and when it arrived (phone clock).
  final Fetched<List<DeviceListItem>> devices;

  static const _version = 1;

  Map<String, Object?> toJson() => {
    'v': _version,
    'userId': userId,
    'savedAt': devices.fetchedAt.toUtc().toIso8601String(),
    'devices': [for (final device in devices.value) device.toJson()],
  };

  @override
  bool operator ==(Object other) =>
      other is DeviceSnapshot &&
      other.userId == userId &&
      other.devices == devices;

  @override
  int get hashCode => Object.hash(userId, devices);
}

/// Where [DeviceSnapshot]s live, one per [ScopeKey] (instance, account and
/// home). Every method never throws: a storage failure only means no
/// snapshot.
abstract interface class DeviceSnapshotStore {
  Future<DeviceSnapshot?> read(ScopeKey scope);

  Future<void> write(ScopeKey scope, DeviceSnapshot snapshot);

  /// Removes the snapshots of every user and home of [profileId] (logout,
  /// user change, forgotten, replaced or reset appliance, lost session).
  Future<void> wipe(String profileId);

  /// Removes the snapshots of [userId] that belong to none of [homes]: those
  /// of homes no longer accessible, and those without a home. Only for a GI
  /// Core with homes.
  Future<void> retainHomes({
    required String profileId,
    required String userId,
    required Set<String> homes,
  });
}

/// Whether [key] is a snapshot of [userId] that is of none of [homes].
bool _outside(String key, String profileId, String userId, Set<String> homes) {
  final own = ScopeKey.snapshotsOfUser(profileId, userId);
  if (key != own && !key.startsWith('$own/')) return false;
  return !homes.any(
    (home) =>
        key ==
        ScopeKey(instance: profileId, user: userId, home: home).snapshotKey,
  );
}

/// [DeviceSnapshotStore] in secure storage, i.e. encrypted at rest by the
/// Keychain (iOS, this device only, never synced) or the Keystore-backed
/// cipher (Android), like the session (plan §7.1, §8.3). Nothing goes to
/// plain files or preferences.
final class SecureDeviceSnapshotStore implements DeviceSnapshotStore {
  const new(this._storage);

  final FlutterSecureStorage _storage;

  @override
  Future<DeviceSnapshot?> read(ScopeKey scope) async {
    var key = scope.snapshotKey;
    final String? raw;
    try {
      var found = await _storage.read(key: key);
      if (found == null && scope.home == null) {
        key = scope.legacySnapshotKey;
        found = await _storage.read(key: key);
      }
      raw = found;
    } on Object {
      return null;
    }
    if (raw == null) return null;
    try {
      final snapshot = DeviceSnapshot.fromJson(
        jsonDecode(raw) as Map<String, Object?>,
      );
      return snapshot.userId == scope.user ? snapshot : null;
    } on Object {
      // Unreadable (an older app version, a model change): useless.
      await _delete(key);
      return null;
    }
  }

  @override
  Future<void> write(ScopeKey scope, DeviceSnapshot snapshot) async {
    try {
      await _storage.write(
        key: scope.snapshotKey,
        value: jsonEncode(snapshot.toJson()),
      );
    } on Object {
      // Best effort: the next good list tries again.
      return;
    }
    if (scope.home == null) await _delete(scope.legacySnapshotKey);
  }

  @override
  Future<void> wipe(String profileId) {
    final prefix = ScopeKey.snapshotsOf(profileId);
    return _deleteWhere((key) => key.startsWith(prefix));
  }

  @override
  Future<void> retainHomes({
    required String profileId,
    required String userId,
    required Set<String> homes,
  }) => _deleteWhere((key) => _outside(key, profileId, userId, homes));

  Future<void> _deleteWhere(bool Function(String key) test) async {
    try {
      final all = await _storage.readAll();
      for (final key in all.keys) {
        if (test(key)) await _delete(key);
      }
    } on Object {
      // Secure storage unavailable; the entries are scoped to this profile,
      // user and home and are never shown for anything else.
    }
  }

  Future<void> _delete(String key) async {
    try {
      await _storage.delete(key: key);
    } on Object {
      // See [_deleteWhere].
    }
  }
}

/// [DeviceSnapshotStore] in memory: demo mode (nothing real is stored) and
/// tests.
final class MemoryDeviceSnapshotStore implements DeviceSnapshotStore {
  final Map<String, DeviceSnapshot> entries = {};

  @override
  Future<DeviceSnapshot?> read(ScopeKey scope) async =>
      entries[scope.snapshotKey] ??
      (scope.home == null ? entries[scope.legacySnapshotKey] : null);

  @override
  Future<void> write(ScopeKey scope, DeviceSnapshot snapshot) async {
    entries[scope.snapshotKey] = snapshot;
    if (scope.home == null) entries.remove(scope.legacySnapshotKey);
  }

  @override
  Future<void> wipe(String profileId) async => entries.removeWhere(
    (key, _) => key.startsWith(ScopeKey.snapshotsOf(profileId)),
  );

  @override
  Future<void> retainHomes({
    required String profileId,
    required String userId,
    required Set<String> homes,
  }) async =>
      entries.removeWhere((key, _) => _outside(key, profileId, userId, homes));
}
