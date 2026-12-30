import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

/// Persists the stable `appInstallId` (UUID v4) and push sync flags across
/// app launches.
final class PushInstallStore {
  /// With [demo] set, writes stay in memory: demo mode changes nothing real.
  new(this._prefs, {this.demo = false});

  static const appInstallIdKey = 'push.app_install_id';
  static const pendingSyncKey = 'push.pending_sync';
  static const permissionPromptedKey = 'push.permission_prompted';
  static const pushDisabledByUserKey = 'push.disabled_by_user';

  static const tokenDeletionPendingKey = 'push.token_deletion_pending';
  static const tokenInstancesKey = 'push.token_instances';

  static const Set<String> keys = {
    appInstallIdKey,
    pendingSyncKey,
    permissionPromptedKey,
    pushDisabledByUserKey,
    tokenDeletionPendingKey,
    tokenInstancesKey,
  };

  final SharedPreferencesWithCache _prefs;
  final bool demo;
  bool _demoDisabled = false;

  /// Returns the existing `appInstallId` or generates and persists a new
  /// UUID v4 for this app installation.
  Future<String> getOrCreateInstallId() async {
    final existing = _prefs.getString(appInstallIdKey);
    if (existing != null && existing.length >= 8) return existing;
    final generated = _uuidV4();
    await _prefs.setString(appInstallIdKey, generated);
    return generated;
  }

  String? get installId => _prefs.getString(appInstallIdKey);

  bool get isPendingSync => _prefs.getBool(pendingSyncKey) ?? false;

  Future<void> setPendingSync(bool value) => _setBool(pendingSyncKey, value);

  bool get permissionPrompted => _prefs.getBool(permissionPromptedKey) ?? false;

  Future<void> setPermissionPrompted(bool value) =>
      _setBool(permissionPromptedKey, value);

  bool get disabledByUser =>
      demo ? _demoDisabled : _prefs.getBool(pushDisabledByUserKey) ?? false;

  Future<void> setDisabledByUser(bool value) async {
    if (demo) {
      _demoDisabled = value;
    } else {
      await _setBool(pushDisabledByUserKey, value);
    }
  }

  /// The FCM token still has to be deleted: an account that was signed out
  /// may otherwise keep sending to this phone.
  bool get tokenDeletionPending =>
      !demo && (_prefs.getBool(tokenDeletionPendingKey) ?? false);

  Future<void> setTokenDeletionPending(bool value) =>
      _setBool(tokenDeletionPendingKey, value);

  /// Profile ids of the instances the current FCM token was registered with.
  List<String> get tokenInstances =>
      _prefs.getStringList(tokenInstancesKey) ?? const [];

  Future<void> addTokenInstance(String profileId) async {
    if (demo || tokenInstances.contains(profileId)) return;
    await _prefs.setStringList(tokenInstancesKey, [
      ...tokenInstances,
      profileId,
    ]);
  }

  Future<void> clearTokenInstances() async {
    if (demo) return;
    await _prefs.remove(tokenInstancesKey);
  }

  Future<void> _setBool(String key, bool value) async {
    if (demo) return;
    await _prefs.setBool(key, value);
  }

  static String _uuidV4() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    String hex(int start, int end) => bytes
        .sublist(start, end)
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${hex(0, 4)}-${hex(4, 6)}-${hex(6, 8)}-${hex(8, 10)}-'
        '${hex(10, 16)}';
  }
}
