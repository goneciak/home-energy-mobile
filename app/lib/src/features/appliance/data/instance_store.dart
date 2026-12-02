import 'dart:convert';

import 'package:gi_home/src/features/appliance/data/appliance_profile_store.dart';
import 'package:gi_home/src/features/appliance/domain/appliance_profile.dart';
import 'package:gi_home/src/features/appliance/domain/instance_parts.dart';
import 'package:gi_home/src/features/appliance/domain/instance_registry.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists the [InstanceRegistry] under one key, so every change is a
/// single write:
///
/// ```json
/// {"version": 2, "activeId": "…",
///  "instances": [{"identity": {…}, "path": {"type": "lan", …}}]}
/// ```
///
/// The single profile of earlier versions (`appliance_profile.v1`) is read
/// as one instance with the same id, so its session, home choice and device
/// snapshot stay. The new value is written before the old one is removed: an
/// interruption leaves the old one, or both, and the next run finishes.
final class InstanceStore {
  const new(this._prefs);

  static const key = 'instances.v2';
  static const version = 2;

  /// Keys this store owns; part of the preferences cache allow-list.
  static const Set<String> keys = {key, ApplianceProfileStore.profileKey};

  final SharedPreferencesWithCache _prefs;

  ApplianceProfileStore get _legacy => ApplianceProfileStore(_prefs);

  /// Whether anything is stored, readable or not (the preferences survived,
  /// so this is no fresh install).
  bool get hasStoredData => keys.any(_prefs.containsKey);

  /// Never throws. Entries that cannot be decoded are left out.
  InstanceRegistry read() {
    final stored = _readCurrent();
    final old = _legacy.read();
    if (old == null) return stored ?? InstanceRegistry.empty;
    if (stored == null || stored.isEmpty) {
      return InstanceRegistry(instances: [old]);
    }
    // Left over from an interrupted migration, or saved by an older app
    // version installed in between: only an unknown appliance is taken.
    final known = stored.instances.any(
      (i) =>
          i.profileId == old.profileId ||
          (i.initializedAt != null && i.initializedAt == old.initializedAt),
    );
    return known ? stored : stored.put(old, activate: true);
  }

  /// Moves an old value into the new one. Safe to repeat; run on start.
  Future<void> migrate() async {
    if (!_prefs.containsKey(ApplianceProfileStore.profileKey)) return;
    final registry = read();
    // An unreadable old value with nothing else stored is left alone.
    if (registry.isEmpty) return;
    try {
      await write(registry);
    } on Object {
      // Still readable from the old value; migrated next time.
    }
  }

  Future<void> write(InstanceRegistry registry) async {
    if (registry.isEmpty) {
      await _legacy.clear();
      await _prefs.remove(key);
      return;
    }
    await _prefs.setString(
      key,
      jsonEncode({
        'version': version,
        'activeId': registry.activeId,
        'instances': [
          for (final instance in registry.instances)
            {
              'identity': instance.identity.toJson(),
              'path': instance.path.toJson(),
            },
        ],
      }),
    );
    if (_prefs.containsKey(ApplianceProfileStore.profileKey)) {
      await _legacy.clear();
    }
  }

  InstanceRegistry? _readCurrent() {
    try {
      final raw = _prefs.getString(key);
      if (raw == null) return null;
      if (jsonDecode(raw) case final Map<String, Object?> root
          when root['version'] == version) {
        final entries = root['instances']! as List<Object?>;
        final activeId = root['activeId'];
        return InstanceRegistry(
          instances: [for (final entry in entries) ?_decode(entry)],
          activeId: activeId is String ? activeId : null,
        );
      }
    } on Object {
      // Malformed: as if nothing were stored.
    }
    return null;
  }

  static ApplianceProfile? _decode(Object? entry) {
    try {
      if (entry case {
        'identity': final Map<String, Object?> identity,
        'path': final Map<String, Object?> path,
      }) {
        return ApplianceProfile.fromParts(
          InstanceIdentity.fromJson(identity),
          ConnectionPath.fromJson(path),
        );
      }
    } on Object {
      // One broken entry does not cost the others.
    }
    return null;
  }
}
