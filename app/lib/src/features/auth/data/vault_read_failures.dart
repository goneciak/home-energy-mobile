import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Consecutive failed reads of a profile's secure-storage entry, kept in
/// shared preferences so the count survives app restarts (plan §7.1).
///
/// One key holds `{counts: {profileId: count}}`: the preferences cache needs
/// a fixed allow-list. The single `{profileId, count}` of earlier versions is
/// still read.
///
/// Nothing here throws: a preference that cannot be written only means the
/// count is kept in memory for this run.
final class VaultReadFailures {
  new(this._prefs, {required this.profileId});

  static const key = 'vault_read_failures.v1';

  /// Keys this store owns; part of the preferences cache allow-list.
  static const Set<String> keys = {key};

  final SharedPreferencesWithCache _prefs;
  final String profileId;
  int? _count;

  /// Failures in a row since the last successful read.
  int get count => _count ??= _load();

  /// Counts one more failure and returns the new total.
  Future<int> increment() async {
    final next = count + 1;
    _count = next;
    try {
      await _store(next);
    } on Object {
      // Kept in memory; the next run starts from the last stored value.
    }
    return next;
  }

  /// Forgets the failures (a successful read, write or clear).
  Future<void> reset() async {
    if (count == 0) return;
    _count = 0;
    try {
      await _store(0);
    } on Object {
      // A stale count of another run only shortens the next failure streak.
    }
  }

  /// Writes this profile's count, leaving the others as they are.
  Future<void> _store(int value) {
    final counts = _all()..remove(profileId);
    if (value > 0) counts[profileId] = value;
    return counts.isEmpty
        ? _prefs.remove(key)
        : _prefs.setString(key, jsonEncode({'counts': counts}));
  }

  int _load() => _all()[profileId] ?? 0;

  Map<String, int> _all() {
    try {
      final raw = _prefs.getString(key);
      if (raw == null) return {};
      switch (jsonDecode(raw)) {
        case {'counts': final Map<String, Object?> counts}:
          return {
            for (final MapEntry(:key, :value) in counts.entries)
              if (value is int && value > 0) key: value,
          };
        case {'profileId': final String id, 'count': final int stored}
            when stored > 0:
          return {id: stored};
      }
    } on Object {
      // Malformed or unreadable: start counting again.
    }
    return {};
  }
}
