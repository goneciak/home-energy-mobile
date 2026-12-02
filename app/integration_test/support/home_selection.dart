import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/app/gi_home_app.dart';
import 'package:gi_home/src/features/homes/application/home_context_notifier.dart';
import 'package:gi_home/src/features/homes/domain/home_context.dart';
import 'package:material_ui/material_ui.dart';

/// The home `tools/seed_core.dart` puts its devices in, by the seeder's own
/// rule: an owned home other than the second one of `--multi-home`,
/// preferably with the name a new GI Core gives its first home. Neither its
/// id nor that name is the same on every stack.
HomeSummary seededHome(List<HomeSummary> homes) {
  final owned = homes.where(
    (home) => home.role == HomeRole.owner && home.name != 'Domek letniskowy',
  );
  return owned.where((home) => home.name == 'Mój dom').firstOrNull ??
      owned.first;
}

/// After a login: waits until the app knows the homes and, when it asks for
/// one, chooses the home that holds the seeded devices by tapping the
/// `home-choice-<id>` row of the [seededHome].
///
/// Returns once that home is active (chosen here, taken by itself, or
/// remembered from an earlier login and, if it was another one, switched to
/// the seeded one), or the GI Core has none (an older one). The shell is
/// already on screen while the homes load, so a [NavigationBar] alone proves
/// none of this.
Future<void> chooseSeededHome(
  WidgetTester tester, {
  Duration timeout = const Duration(seconds: 45),
}) async {
  final deadline = DateTime.now().add(timeout);
  String? chosen;
  while (true) {
    final app = find.byType(GiHomeApp);
    final homes = app.evaluate().isEmpty
        ? null
        : ProviderScope.containerOf(
            tester.element(app),
            listen: false,
          ).read(homeContextProvider);
    final settled = homes is HomesActive || homes is HomesUnsupported;
    if (settled && find.byType(NavigationBar).evaluate().isNotEmpty) {
      if (homes case HomesActive(:final home, homes: final all)) {
        // A home remembered from an earlier login may be active without the
        // selection screen: it only has to be the seeded one.
        final seeded = seededHome(all).id;
        if (home.id != seeded) {
          await ProviderScope.containerOf(
            tester.element(app),
            listen: false,
          ).read(homeContextProvider.notifier).select(seeded);
          await tester.pump(const Duration(milliseconds: 200));
          continue;
        }
      }
      return;
    }
    if (chosen == null && homes is HomesNeedSelection) {
      final id = seededHome(homes.homes).id;
      final choice = find.byKey(ValueKey('home-choice-$id'));
      if (choice.evaluate().isNotEmpty) {
        // Let the route transition finish before tapping.
        await Future<void>.delayed(const Duration(milliseconds: 600));
        await tester.pump();
        await Scrollable.ensureVisible(tester.element(choice), alignment: 0.5);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(choice);
        chosen = id;
      }
    }
    if (DateTime.now().isAfter(deadline)) {
      fail('Timed out after $timeout choosing the home. Homes: $homes');
    }
    await tester.pump(const Duration(milliseconds: 200));
  }
}
