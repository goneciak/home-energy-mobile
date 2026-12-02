import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/data/scope_key.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/lifecycle/app_foreground.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/devices/application/device_repositories.dart';
import 'package:gi_home/src/features/home/presentation/home_screen.dart';
import 'package:gi_home/src/features/homes/application/data_scope.dart';
import 'package:gi_home/src/features/pairing/application/pairing_providers.dart';
import 'package:gi_home/src/features/pairing/data/pairing_store.dart';
import 'package:gi_home/src/features/pairing/domain/pairing_flow.dart';
import 'package:gi_home/src/features/pairing/presentation/add_device_entry.dart';
import 'package:gi_home/src/features/pairing/presentation/add_device_screen.dart';
import 'package:gi_home/src/features/pairing/presentation/unpair_section.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/accessibility.dart';
import '../../support/boiler_fixtures.dart';
import '../../support/fake_device_source.dart';
import '../../support/fixtures.dart';
import '../../support/home_access.dart';
import '../../support/test_app.dart';
import 'pairing_fixtures.dart';

void main() {
  late FakePairingSource source;

  setUp(() => source = FakePairingSource());

  List<Override> overrides() => [
    pairingSourceProvider.overrideWithValue(source),
    pairingStoreProvider.overrideWithValue(MemoryPairingStore()),
    deviceReadSourceProvider.overrideWithValue(FakeDeviceSource()),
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
    homesOverride(activeHome(HomeRole.owner)),
    dataScopeProvider.overrideWithValue(
      const DataScope(
        key: ScopeKey(instance: 'p', user: 'u', home: testHomeId),
        homeId: testHomeId,
      ),
    ),
  ];

  /// A 320 dp wide phone at 200% text.
  void smallPhone(WidgetTester tester) {
    tester.view
      ..physicalSize = const Size(960, 1704)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  for (final locale in const [Locale('pl'), Locale('en')]) {
    testWidgets('adding fits 320 wide at 200% text ($locale)', (tester) async {
      smallPhone(tester);
      await tester.pumpWidget(
        testScreen(
          const AddDeviceScreen(),
          overrides: overrides(),
          locale: locale,
        ),
      );
      await tester.pumpAndSettle();
      final l10n = lookupAppLocalizations(locale);
      Future<void> show(Finder finder) async {
        await tester.scrollUntilVisible(
          finder,
          100,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump();
      }

      await show(find.text(l10n.pairingCodeHint));
      expect(
        tester
            .renderObject<RenderParagraph>(find.text(l10n.pairingCodeHint))
            .didExceedMaxLines,
        isFalse,
      );
      await show(find.byKey(const ValueKey('pairing-code')));
      await tester.enterText(
        find.byKey(const ValueKey('pairing-code')),
        '4f7k2pq9',
      );
      await show(find.byKey(const ValueKey('pairing-name')));
      await tester.enterText(
        find.byKey(const ValueKey('pairing-name')),
        'Kocioł',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await show(find.byKey(const ValueKey('pairing-submit')));
      await tester.pumpAndSettle();
      await expectAccessibilityGuidelines(tester);
      await tester.tap(find.byKey(const ValueKey('pairing-submit')));
      await tester.pump();
      await tester.pump();
      await show(find.byKey(const ValueKey('pairing-cancel')));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('unpairing fits 320 wide at 200% text ($locale)', (
      tester,
    ) async {
      smallPhone(tester);
      await tester.pumpWidget(
        testScreen(
          Scaffold(
            body: ListView(
              children: [
                UnpairSection(
                  device: boilerDetail().copyWith(
                    communicationMode: CommunicationMode.giEdgeV1,
                    homeId: testHomeId,
                  ),
                ),
              ],
            ),
          ),
          overrides: overrides(),
          locale: locale,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('device-unpair')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.byKey(const ValueKey('unpair-confirm')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('unpair-confirm')));
      await tester.pumpAndSettle();
      expect(source.unpairs, 1);
      expect(tester.takeException(), isNull);
    });
  }

  for (final (name, flow) in <(String, PairingFlow)>[
    ('ended', const PairingEnded(PairingEnd.expired)),
    ('done', const PairingDone('dev-1')),
  ]) {
    testWidgets('an unseen $name pairing is not called one in progress', (
      tester,
    ) async {
      await tester.pumpWidget(
        testScreen(
          const Scaffold(
            body: AddDeviceEntry(shown: AddDeviceEntryShown.onlyOpen),
          ),
          overrides: [
            ...overrides(),
            pairingControllerProvider.overrideWithBuild((_, _) => flow),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ListTile), findsOneWidget);
      expect(find.text('Parowanie w toku'), findsNothing);
      expect(
        find.text(
          name == 'done' ? 'Urządzenie sparowane' : 'Parowanie zakończone',
        ),
        findsOneWidget,
      );
    });
  }

  for (final devices in [0, 1]) {
    testWidgets('Home shows an open pairing once ($devices devices)', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(1200, 9000)
        ..devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        testScreen(
          const HomeScreen(),
          overrides: [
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
            homesOverride(activeHome(HomeRole.owner)),
            dataScopeProvider.overrideWithValue(
              const DataScope(
                key: ScopeKey(instance: 'p', user: 'u', home: testHomeId),
                homeId: testHomeId,
              ),
            ),
            pairingSourceProvider.overrideWithValue(source),
            pairingStoreProvider.overrideWithValue(MemoryPairingStore()),
            deviceReadSourceProvider.overrideWithValue(
              FakeDeviceSource(
                deviceList: [
                  if (devices == 1)
                    listedDevice({'id': 'dev-1', 'homeId': testHomeId}),
                ],
              ),
            ),
            appForegroundProvider.overrideWithValue(AppForeground()),
            clockProvider.overrideWithValue(DateTime.now),
            pairingControllerProvider.overrideWithBuild(
              (_, _) => PairingWaiting(pairing(PairingState.awaitingConfirm)),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Parowanie w toku'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }

  FilledButton submit(WidgetTester tester) =>
      tester.widget(find.byKey(const ValueKey('pairing-submit')));

  testWidgets('the code is formatted, then the device is waited for', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1200, 3600)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      testScreen(const AddDeviceScreen(), overrides: overrides()),
    );
    await tester.pumpAndSettle();
    expect(submit(tester).onPressed, isNull);

    await tester.enterText(
      find.byKey(const ValueKey('pairing-code')),
      '4f7ko1il',
    );
    await tester.enterText(
      find.byKey(const ValueKey('pairing-name')),
      'Kocioł',
    );
    await tester.pumpAndSettle();
    expect(find.text('4F7K-0111'), findsOneWidget);
    await expectAccessibilityGuidelines(tester);

    await tester.tap(find.byKey(const ValueKey('pairing-submit')));
    await tester.pump();
    await tester.pump();

    expect(source.claims, 1);
    expect(find.text('Potwierdź na urządzeniu'), findsOneWidget);
    expect(find.textContaining('4F7K'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('pairing-cancel')));
    await tester.pump();
    await tester.pump();
    expect(find.text('Parowanie anulowano.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
