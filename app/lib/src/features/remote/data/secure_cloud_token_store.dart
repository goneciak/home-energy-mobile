import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:gi_core_api/gi_core_api.dart';

/// The GI Cloud token of one remote appliance in the Keychain / Android
/// Keystore, under the profile prefix a reinstall wipes. The cloud password
/// and the gateway cookie are never stored.
final class SecureCloudTokenStore implements CloudTokenStore {
  const new({required this._storage, required this.profileId});

  final FlutterSecureStorage _storage;
  final String profileId;

  static String keyFor(String profileId) => 'p/$profileId/cloud';

  /// Throws when secure storage cannot be read; an entry that cannot be
  /// decoded is removed.
  @override
  Future<CloudToken?> read() async {
    final raw = await _storage.read(key: keyFor(profileId));
    if (raw == null) return null;
    CloudToken? token;
    try {
      token = CloudToken.tryFromJson(jsonDecode(raw));
    } on FormatException {
      token = null;
    }
    if (token == null) await clear();
    return token;
  }

  @override
  Future<void> write(CloudToken token) =>
      _storage.write(key: keyFor(profileId), value: jsonEncode(token.toJson()));

  @override
  Future<void> clear() => _storage.delete(key: keyFor(profileId));
}
