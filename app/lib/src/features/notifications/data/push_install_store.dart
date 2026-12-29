import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

/// Persists the stable `appInstallId` (UUID v4) and push sync flags across
/// app launches.
final class PushInstallStore {
  new(this._prefs);

  static const appInstallIdKey = 'push.app_install_id';
  static const pendingSyncKey = 'push.pending_sync';
  static const permissionPromptedKey = 'push.permission_prompted';
  static const pushDisabledByUserKey = 'push.disabled_by_user';

  static const Set<String> keys = {
    appInstallIdKey,
    pendingSyncKey,
    permissionPromptedKey,
    pushDisabledByUserKey,
  };

  final SharedPreferencesWithCache _prefs;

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

  Future<void> setPendingSync(bool value) =>
      _prefs.setBool(pendingSyncKey, value);

  bool get permissionPrompted => _prefs.getBool(permissionPromptedKey) ?? false;

  Future<void> setPermissionPrompted(bool value) =>
      _prefs.setBool(permissionPromptedKey, value);

  bool get disabledByUser => _prefs.getBool(pushDisabledByUserKey) ?? false;

  Future<void> setDisabledByUser(bool value) =>
      _prefs.setBool(pushDisabledByUserKey, value);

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
