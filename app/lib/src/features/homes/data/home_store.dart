import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/data/scope_key.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What is remembered about the homes of one account on one GI Core.
typedef RememberedHomes = ({String? homeId, HomeSupport support});

/// Remembers the selected home (and whether GI Core has homes) per instance
/// and account, and keeps the last list of homes for when it cannot be read.
/// Nothing here throws: all of it can be read again from GI Core.
abstract interface class HomeStore {
  RememberedHomes read({required String profileId, required String userId});

  Future<void> remember({
    required String profileId,
    required String userId,
    required RememberedHomes value,
  });

  Future<List<HomeSummary>> readHomes({
    required String profileId,
    required String userId,
  });

  Future<void> writeHomes({
    required String profileId,
    required String userId,
    required List<HomeSummary> homes,
  });

  /// Removes the cached list (the session ended).
  Future<void> wipeCache(String profileId);

  /// Removes everything of an appliance that is forgotten.
  Future<void> forget(String profileId);
}

const RememberedHomes _nothing = (homeId: null, support: HomeSupport.unknown);

/// The selection lives in preferences, the list in secure storage under the
/// profile prefix, so a reinstall wipes it too.
final class DeviceHomeStore implements HomeStore {
  const new(this._prefs, this._storage);

  static const key = 'home_selection.v1';

  /// Keys this store owns; part of the preferences cache allow-list.
  static const Set<String> keys = {key};

  static String cacheKey(String profileId) => ScopeKey.homesKey(profileId);

  final SharedPreferencesWithCache _prefs;
  final FlutterSecureStorage _storage;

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

  Future<void> _save(Map<String, Object?> all) async {
    try {
      await _prefs.setString(key, jsonEncode(all));
    } on Object {
      // Chosen again next time.
    }
  }

  @override
  RememberedHomes read({required String profileId, required String userId}) {
    if (_all()[ScopeKey.selectionKey(profileId, userId)]
        case final Map<String, Object?> entry) {
      final homeId = entry['homeId'];
      return (
        homeId: homeId is String ? homeId : null,
        support:
            HomeSupport.values.asNameMap()[entry['support']] ??
            HomeSupport.unknown,
      );
    }
    return _nothing;
  }

  @override
  Future<void> remember({
    required String profileId,
    required String userId,
    required RememberedHomes value,
  }) => _save({
    ..._all(),
    ScopeKey.selectionKey(profileId, userId): {
      'homeId': value.homeId,
      'support': value.support.name,
    },
  });

  @override
  Future<List<HomeSummary>> readHomes({
    required String profileId,
    required String userId,
  }) async {
    try {
      final raw = await _storage.read(key: cacheKey(profileId));
      if (raw == null) return const [];
      if (jsonDecode(raw)
          case {'userId': final String owner, 'homes': final List<Object?> list}
          when owner == userId) {
        return [
          for (final home in list)
            HomeSummary.fromJson(home! as Map<String, dynamic>),
        ];
      }
    } on Object {
      // Unreadable: nothing to show.
    }
    return const [];
  }

  @override
  Future<void> writeHomes({
    required String profileId,
    required String userId,
    required List<HomeSummary> homes,
  }) async {
    try {
      await _storage.write(
        key: cacheKey(profileId),
        value: jsonEncode({
          'userId': userId,
          'homes': [for (final home in homes) home.toJson()],
        }),
      );
    } on Object {
      // Only a cache.
    }
  }

  @override
  Future<void> wipeCache(String profileId) async {
    try {
      await _storage.delete(key: cacheKey(profileId));
    } on Object {
      // Scoped to the profile and checked against the user on reading.
    }
  }

  @override
  Future<void> forget(String profileId) async {
    final all = _all();
    final before = all.length;
    all.removeWhere(
      (entry, _) => entry.startsWith(ScopeKey.selectionsOf(profileId)),
    );
    if (all.length != before) await _save(all);
    await wipeCache(profileId);
  }
}

/// The store of the demo mode, which never writes anything real.
final class MemoryHomeStore implements HomeStore {
  final _remembered = <String, RememberedHomes>{};
  final _homes = <String, List<HomeSummary>>{};

  @override
  RememberedHomes read({required String profileId, required String userId}) =>
      _remembered[ScopeKey.selectionKey(profileId, userId)] ?? _nothing;

  @override
  Future<void> remember({
    required String profileId,
    required String userId,
    required RememberedHomes value,
  }) async => _remembered[ScopeKey.selectionKey(profileId, userId)] = value;

  @override
  Future<List<HomeSummary>> readHomes({
    required String profileId,
    required String userId,
  }) async => _homes[ScopeKey.selectionKey(profileId, userId)] ?? const [];

  @override
  Future<void> writeHomes({
    required String profileId,
    required String userId,
    required List<HomeSummary> homes,
  }) async => _homes[ScopeKey.selectionKey(profileId, userId)] = homes;

  @override
  Future<void> wipeCache(String profileId) async => _homes.removeWhere(
    (key, _) => key.startsWith(ScopeKey.selectionsOf(profileId)),
  );

  @override
  Future<void> forget(String profileId) async {
    _remembered.removeWhere(
      (key, _) => key.startsWith(ScopeKey.selectionsOf(profileId)),
    );
    await wipeCache(profileId);
  }
}
