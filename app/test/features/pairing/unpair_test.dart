import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/pairing/application/pairing_providers.dart';
import 'package:gi_home/src/features/pairing/presentation/unpair_section.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/boiler_fixtures.dart';
import '../../support/home_access.dart';
import '../../support/test_app.dart';
import 'pairing_fixtures.dart';

void main() {
  late FakePairingSource source;

  setUp(() => source = FakePairingSource());

  List<Override> overrides(HomeRole role) => [
    pairingSourceProvider.overrideWithValue(source),
    giCoreClientProvider.overrideWithValue(null),
    currentUserProvider.overrideWithValue(
      const CurrentUser(
        id: 'u',
        email: 'a@example.test',
        firstName: 'A',
        mustChangePassword: false,
        role: UserRole.owner,
      ),
    ),
    homesOverride(activeHome(role)),
  ];

  Future<void> pump(WidgetTester tester, HomeRole role) => tester.pumpWidget(
    testScreen(
      Scaffold(
        body: UnpairSection(
          device: boilerDetail().copyWith(
            communicationMode: CommunicationMode.giEdgeV1,
            homeId: testHomeId,
          ),
        ),
      ),
      overrides: overrides(role),
    ),
  );

  testWidgets('unpairs only after the consequences were confirmed', (
    tester,
  ) async {
    await pump(tester, HomeRole.owner);
    await tester.tap(find.byKey(const ValueKey('device-unpair')));
    await tester.pumpAndSettle();
    expect(find.textContaining('unieważnione'), findsOneWidget);
    await tester.tap(find.text('Anuluj'));
    await tester.pumpAndSettle();
    expect(source.unpairs, 0);

    await tester.tap(find.byKey(const ValueKey('device-unpair')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('unpair-confirm')));
    await tester.pumpAndSettle();
    expect(source.unpairs, 1);
    expect(find.textContaining('Urządzenie rozparowane'), findsOneWidget);
  });

  testWidgets('says when GI Cloud did not confirm', (tester) async {
    source.onUnpair = () async => const DeviceUnpairResult(
      deviceId: 'd',
      unpaired: true,
      cloudIdentityRevoked: false,
    );
    await pump(tester, HomeRole.owner);
    await tester.tap(find.byKey(const ValueKey('device-unpair')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('unpair-confirm')));
    await tester.pumpAndSettle();
    expect(find.textContaining('GI Cloud nie potwierdził'), findsOneWidget);
  });

  testWidgets('a member of the home is offered nothing', (tester) async {
    await pump(tester, HomeRole.member);
    expect(find.byKey(const ValueKey('device-unpair')), findsNothing);
  });
}
