import 'dart:convert';

import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/data/scope_key.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembers the open pairing of each home, so that it can be followed up
/// after the app was closed: GI Core finishes a pairing only while somebody
/// asks about it. The pairing code is never part of it. Nothing here throws.
abstract interface class PairingStore {
  DevicePairing? read(ScopeKey scope, {required DateTime now});

  /// [pairing] `null` forgets it.
  Future<void> write(
    ScopeKey scope,
    DevicePairing? pairing, {
    required DateTime now,
  });
}

/// GI Core gives a pairing 13 minutes; anything older than this is over.
const pairingKeptFor = Duration(hours: 1);

String _entryOf(ScopeKey scope) =>
    '${ScopeKey.selectionKey(scope.instance, scope.user)}|${scope.home}';

final class DevicePairingStore implements PairingStore {
  const new(this._prefs);

  static const key = 'device_pairing.v1';

  /// Keys this store owns; part of the preferences cache allow-list.
  static const Set<String> keys = {key};

  final SharedPreferencesWithCache _prefs;

  Map<String, Object?> _all() {
    try {
      final raw = _prefs.getString(key);
      if (raw == null) return {};
      if (jsonDecode(raw) case final Map<String, Object?> map) return map;
    } on Object {
      // Malformed: start over.
    }
    return {};
  }

  @override
  DevicePairing? read(ScopeKey scope, {required DateTime now}) {
    try {
      if (_all()[_entryOf(scope)]
          case {'at': final String at, 'pairing': final Map<String, Object?> p}
          when now.difference(DateTime.parse(at)) < pairingKeptFor) {
        return DevicePairing.fromJson(p);
      }
    } on Object {
      // Unreadable: nothing to follow up.
    }
    return null;
  }

  @override
  Future<void> write(
    ScopeKey scope,
    DevicePairing? pairing, {
    required DateTime now,
  }) async {
    try {
      final all = _all();
      if (pairing == null) {
        if (all.remove(_entryOf(scope)) == null) return;
      } else {
        all[_entryOf(scope)] = {
          'at': now.toUtc().toIso8601String(),
          'pairing': pairing.toJson(),
        };
      }
      await _prefs.setString(key, jsonEncode(all));
    } on Object {
      // Only a convenience: the open screen keeps following the pairing.
    }
  }
}

/// The store of the demo mode and of screens hosted without preferences.
final class MemoryPairingStore implements PairingStore {
  final entries = <String, DevicePairing>{};

  @override
  DevicePairing? read(ScopeKey scope, {required DateTime now}) =>
      entries[_entryOf(scope)];

  @override
  Future<void> write(
    ScopeKey scope,
    DevicePairing? pairing, {
    required DateTime now,
  }) async {
    if (pairing == null) {
      entries.remove(_entryOf(scope));
    } else {
      entries[_entryOf(scope)] = pairing;
    }
  }
}
