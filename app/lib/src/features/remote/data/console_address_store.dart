import 'package:shared_preferences/shared_preferences.dart';

/// The GI Cloud console address typed last, to pre-fill the field. Not a
/// secret.
final class ConsoleAddressStore {
  const new(this._prefs);

  static const key = 'remote.console.v1';
  static const Set<String> keys = {key};

  final SharedPreferencesWithCache _prefs;

  String? read() => _prefs.getString(key);

  Future<void> write(String address) => _prefs.setString(key, address);
}
