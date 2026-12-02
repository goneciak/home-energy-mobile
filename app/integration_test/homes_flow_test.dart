import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_home/src/app/bootstrap.dart';
import 'package:gi_home/src/core/config/config_providers.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/homes_flow.dart';

/// Homes end to end on a real target, against mock_core on the computer: an
/// older GI Core, its upgrade under a stored session, home selection,
/// switching, revocation and, with a second mock_core, several instances.
///
/// Start the mock from the repo root:
/// `dart run tools/mock_core/bin/mock_core.dart --two-homes --test-hooks`
/// and for the instances flow a second one with
/// `--two-homes --test-hooks --port 3101 --appliance-name "GI Home Domek"`.
///
/// Then, from `app/`:
/// `flutter test integration_test/homes_flow_test.dart -d <device>`
/// `--flavor dev --dart-define-from-file=config/dev.json`
/// with `--dart-define=GI_MOCK_ADDRESS=...` (default `10.0.2.2:3100`) and
/// `--dart-define=GI_MOCK_ADDRESS_B=10.0.2.2:3101` (without it the instances
/// flow is skipped).
///
/// Each test needs freshly started mocks (the sessions and roles stay in
/// them). The same flows run under `flutter test` in
/// `test/app/mock_core_flow_test.dart`.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const address = String.fromEnvironment(
    'GI_MOCK_ADDRESS',
    defaultValue: '10.0.2.2:3100',
  );

  const addressB = String.fromEnvironment('GI_MOCK_ADDRESS_B');

  Future<AppConfig> startClean(WidgetTester tester) async {
    tester.testTextInput.register();
    addTearDown(tester.testTextInput.unregister);
    await SharedPreferencesAsync().clear();
    await const FlutterSecureStorage().deleteAll();
    final config = AppConfig.fromEnvironment(AppFlavor.dev);
    await runGiHome(config: config);
    return config;
  }

  testWidgets('two instances keep their own sessions', (tester) async {
    await startClean(tester);
    await runInstancesFlow(tester, _HookedCore(address), _HookedCore(addressB));
  }, skip: addressB.isEmpty);

  testWidgets('older Core → upgrade → homes → revocation', (tester) async {
    final config = await startClean(tester);
    await runUpgradeAndHomesFlow(
      tester,
      _HookedCore(address),
      restart: () async {
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(milliseconds: 500));
        await runGiHome(config: config);
        await tester.pump();
      },
    );
  });
}

/// A mock_core started with `--test-hooks`.
final class _HookedCore implements FlowCore {
  new(this.address);

  @override
  final String address;

  Future<void> _hook(String name, Map<String, Object?> body) async {
    final dio = Dio();
    try {
      await dio.post<void>('http://$address/__test/$name', data: body);
    } finally {
      dio.close();
    }
  }

  @override
  Future<void> setLegacy({required bool legacy}) =>
      _hook('mode', {'mode': legacy ? 'legacy' : 'current'});

  @override
  Future<void> setRole(String email, String homeId, String? role) =>
      _hook('membership', {'email': email, 'homeId': homeId, 'role': role});

  @override
  Future<void> revokeSessions(String email) =>
      _hook('revoke-sessions', {'email': email});
}
