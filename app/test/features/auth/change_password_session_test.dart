import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/errors/failure_messages.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/auth/application/change_password_controller.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_core_adapter.dart';

/// Changing the password over a real client: this phone stays signed in, and
/// a request whose token was refused is never sent a second time.
void main() {
  final first = '11111111-1111-4111-8111-111111111111.${'A' * 43}';
  final second = '11111111-1111-4111-8111-111111111111.${'B' * 43}';

  late InMemoryTokenVault vault;
  late FakeCoreAdapter core;
  late GiCoreClient client;
  late ProviderContainer container;
  late bool tokenRefused;

  setUp(() async {
    tokenRefused = false;
    core = FakeCoreAdapter({
      'POST /api/v1/auth/login': (_) => jsonReply({
        'accessToken': 'access-1',
        'expiresIn': 900,
        'user': ownerUser,
        'refreshToken': first,
        'refreshExpiresIn': 2592000,
      }),
      'POST /api/v1/auth/refresh': (_) => jsonReply({
        'accessToken': 'access-2',
        'expiresIn': 900,
        'refreshToken': second,
        'refreshExpiresIn': 2591000,
      }),
      'POST /api/v1/users/me/change-password': (_) => tokenRefused
          ? jsonReply({
              'statusCode': 401,
              'code': 'AUTH_ACCESS_TOKEN_EXPIRED',
              'message': 'expired',
              'path': '/api/v1/users/me/change-password',
              'requestId': 'r1',
              'timestamp': '2026-11-17T22:00:00.000Z',
            }, status: 401)
          : jsonReply({'revokedSessions': 2}),
    });
    vault = InMemoryTokenVault();
    client = GiCoreClient.create(
      address: ApplianceAddress.parse('http://192.168.1.10:3000'),
      vault: vault,
      clientInfo: const ClientInfo(appVersion: '0.1.0', platform: 'test'),
      httpClientAdapter: core,
    );
    addTearDown(client.close);
    await client.login(email: 'owner@gihome.test', password: 'Old12345');
    container = ProviderContainer(
      retry: (retryCount, error) => null,
      overrides: [giCoreClientProvider.overrideWithValue(client)],
    );
    addTearDown(container.dispose);
    container.listen(changePasswordControllerProvider, (_, _) {});
  });

  Future<void> submit() => container
      .read(changePasswordControllerProvider.notifier)
      .submit(currentPassword: 'Old12345', newPassword: 'New12345');

  int sent(String path) =>
      core.requests.where((r) => r.uri.path == '/api/v1$path').length;

  test('a change keeps this session and its refresh token', () async {
    await submit();

    expect(
      container.read(changePasswordControllerProvider).value?.revokedSessions,
      2,
    );
    expect(client.session.state, isA<AuthAuthenticated>());
    expect(vault.credential!.value, first);
  });

  test('a refused token refreshes the session, sends nothing again and says '
      'so in both languages', () async {
    tokenRefused = true;

    await submit();

    final error = container.read(changePasswordControllerProvider).error!;
    expect(sent('/users/me/change-password'), 1);
    expect(sent('/auth/refresh'), 1);
    expect(client.session.state, isA<AuthAuthenticated>());
    expect(vault.credential!.value, second);
    final pl = lookupAppLocalizations(const Locale('pl'));
    final en = lookupAppLocalizations(const Locale('en'));
    expect(failureMessage(pl, error), pl.errorSessionRenewedNotRepeated);
    expect(failureMessage(en, error), en.errorSessionRenewedNotRepeated);
    expect(failureMessage(en, error), contains('not carried out'));
  });

  test('a session ended for reuse is explained as such', () {
    final pl = lookupAppLocalizations(const Locale('pl'));

    expect(
      sessionLostMessage(pl, SessionLostReason.refreshTokenReused),
      pl.sessionLostReused,
    );
    expect(
      sessionLostMessage(pl, SessionLostReason.sessionRevoked),
      pl.sessionLostRevoked,
    );
  });
}
