import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/auth/data/reinstall_marker.dart';
import 'package:gi_home/src/features/auth/data/secure_token_vault.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/fake_core_adapter.dart';
import '../../support/test_app.dart';

class MockSecureStorage extends Mock implements FlutterSecureStorage;

/// The stored session across the move to mobile session mode (ADR 0020):
/// an upgraded install stays signed in, a reinstall does not.
void main() {
  const key = 'p/abc123/rt';
  final oldValue = '11111111-1111-4111-8111-111111111111.${'A' * 43}';
  final newValue = '11111111-1111-4111-8111-111111111111.${'B' * 43}';

  /// Exactly what a build without mobile mode wrote.
  final legacyEntry = jsonEncode({
    'name': 'gi_refresh_token',
    'value': oldValue,
    'path': '/api/v1/auth/refresh',
    'obtainedAt': '2026-11-17T22:00:00.000Z',
    'absoluteExpiry': '2026-12-17T22:00:00.000Z',
    'generation': 4,
  });

  late MockSecureStorage storage;
  late Map<String, String> entries;

  setUp(() {
    storage = MockSecureStorage();
    entries = {key: legacyEntry};
    when(() => storage.read(key: any(named: 'key')))
        .thenAnswer((i) async => entries[i.namedArguments[#key] as String]);
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((i) async {
      entries[i.namedArguments[#key] as String] =
          i.namedArguments[#value] as String;
    });
    when(() => storage.delete(key: any(named: 'key'))).thenAnswer((i) async {
      entries.remove(i.namedArguments[#key]);
    });
    when(storage.readAll).thenAnswer((_) async => {...entries});
  });

  test('a stored cookie entry reads as a cookie credential', () async {
    final result = await SecureTokenVault(
      storage: storage,
      profileId: 'abc123',
    ).read();

    final credential = (result as VaultPresent).credential;
    expect(credential.transport, RefreshTransport.cookie);
    expect(credential.value, oldValue);
    expect(credential.generation, 4);
  });

  test('the next refresh stores the body token under the same key, without a '
      'login', () async {
    final core = FakeCoreAdapter({
      ...healthyApplianceRoutes(),
      'POST /api/v1/auth/refresh': (_) => jsonReply({
        'accessToken': 'access-2',
        'expiresIn': 900,
        'refreshToken': newValue,
        'refreshExpiresIn': 1000,
      }),
      'GET /api/v1/auth/me': (_) => jsonReply(ownerUser),
    });
    final client = GiCoreClient.create(
      address: ApplianceAddress.parse('http://192.168.1.10:3000'),
      vault: SecureTokenVault(storage: storage, profileId: 'abc123'),
      clientInfo: const ClientInfo(appVersion: '0.1.0', platform: 'test'),
      httpClientAdapter: core,
      now: () => DateTime.utc(2026, 11, 18),
    );
    addTearDown(client.close);

    expect(await client.restoreSession(), isA<AuthAuthenticated>());

    final stored = jsonDecode(entries[key]!) as Map<String, dynamic>;
    expect(stored['transport'], 'body');
    expect(stored['value'], newValue);
    expect(stored['generation'], 5);
    expect(
      core.requests.map((r) => r.uri.path),
      isNot(contains('/api/v1/auth/login')),
    );
  });

  test('a reinstall wipes a body credential like a cookie', () async {
    entries = {
      key: jsonEncode(
        RefreshCredential(
          transport: RefreshTransport.body,
          value: newValue,
          obtainedAt: DateTime.utc(2026, 11, 17),
        ).toJson(),
      ),
    };

    final wiped = await ReinstallMarker(
      await inMemoryPreferences(),
      storage,
    ).check(hasProfile: false);

    expect(wiped, isTrue);
    expect(entries, isEmpty);
  });
}
