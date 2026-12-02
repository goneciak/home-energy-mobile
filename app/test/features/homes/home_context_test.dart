import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/homes/data/home_store.dart';
import 'package:gi_home/src/features/homes/domain/home_context.dart';
import 'package:gi_home/src/features/homes/domain/permission_resolver.dart';

import '../../support/test_app.dart';

const _a = HomeSummary(id: 'a', name: 'A', role: HomeRole.owner);
const _b = HomeSummary(id: 'b', name: 'B', role: HomeRole.viewer);

void main() {
  group('HomeContext', () {
    test('support per state', () {
      expect(const HomeContext.unsupported().support, HomeSupport.unsupported);
      expect(const HomeContext.loading().support, HomeSupport.unknown);
      for (final homes in const [
        HomeContext.noHome(),
        HomeContext.needsSelection([_a, _b]),
        HomeContext.active(_a, [_a, _b]),
      ]) {
        expect(homes.support, HomeSupport.supported);
      }
      expect(
        const HomeContext.unavailable(knownSupport: HomeSupport.unknown)
            .support,
        HomeSupport.unknown,
      );
    });

    test('the role of the home a resource belongs to', () {
      const active = HomeContext.active(_a, [_a, _b]);
      expect(active.activeHome, _a);
      expect(active.roleFor(null), HomeRole.owner);
      expect(active.roleFor('b'), HomeRole.viewer);
      expect(active.roleFor('gone'), HomeRole.unknown);
      const several = HomeContext.needsSelection([_a, _b]);
      expect(several.activeHome, isNull);
      expect(several.roleFor(null), isNull);
      expect(several.roleFor('b'), HomeRole.viewer);
      expect(const HomeContext.noHome().roleFor(null), HomeRole.unknown);
      // Cached homes grant nothing.
      const offline = HomeContext.unavailable(
        knownSupport: HomeSupport.supported,
        cachedHomes: [_a],
      );
      expect(offline.roleFor('a'), isNull);
      expect(const HomeContext.loading().roleFor('a'), isNull);
      expect(const HomeContext.unsupported().roleFor(null), isNull);
    });

    test('AccessContext asks about the home of the resource', () {
      const access = AccessContext(
        instanceRole: UserRole.admin,
        homes: HomeContext.active(_a, [_a, _b]),
      );
      expect(access.allows(HomeOperation.switchEntity), isTrue);
      expect(
        access.denial(HomeOperation.switchEntity, homeId: 'b'),
        PermissionDenial.homeRole,
      );
      expect(access.explainsDenials, isTrue);
      expect(
        const AccessContext(
          instanceRole: UserRole.admin,
          homes: HomeContext.unsupported(),
        ).explainsDenials,
        isFalse,
      );
    });
  });

  group('HomeStore', () {
    setUp(() => FlutterSecureStorage.setMockInitialValues({}));

    Future<List<HomeStore>> stores() async => [
      DeviceHomeStore(
        await inMemoryPreferences(),
        const FlutterSecureStorage(),
      ),
      MemoryHomeStore(),
    ];

    test('keeps the choice and the list per appliance and account', () async {
      for (final store in await stores()) {
        await store.remember(
          profileId: 'p1',
          userId: 'u1',
          value: (homeId: 'a', support: HomeSupport.supported),
        );
        await store.remember(
          profileId: 'p2',
          userId: 'u1',
          value: (homeId: 'b', support: HomeSupport.supported),
        );
        await store.writeHomes(profileId: 'p1', userId: 'u1', homes: [_a]);

        expect(store.read(profileId: 'p1', userId: 'u1').homeId, 'a');
        expect(store.read(profileId: 'p2', userId: 'u1').homeId, 'b');
        expect(store.read(profileId: 'p1', userId: 'u2').homeId, isNull);
        expect(await store.readHomes(profileId: 'p1', userId: 'u1'), [_a]);
        expect(await store.readHomes(profileId: 'p1', userId: 'u2'), isEmpty);

        // The end of a session drops the list, not the choice.
        await store.wipeCache('p1');
        expect(await store.readHomes(profileId: 'p1', userId: 'u1'), isEmpty);
        expect(store.read(profileId: 'p1', userId: 'u1').homeId, 'a');

        // Forgetting the appliance drops both, of that appliance only.
        await store.forget('p1');
        expect(store.read(profileId: 'p1', userId: 'u1').homeId, isNull);
        expect(store.read(profileId: 'p2', userId: 'u1').homeId, 'b');
      }
    });

    test('unreadable values read as nothing', () async {
      FlutterSecureStorage.setMockInitialValues({
        DeviceHomeStore.cacheKey('p1'): 'not json',
      });
      final prefs = await inMemoryPreferences();
      await prefs.setString(DeviceHomeStore.key, '{broken');
      final store = DeviceHomeStore(prefs, const FlutterSecureStorage());

      expect(store.read(profileId: 'p1', userId: 'u1').homeId, isNull);
      expect(await store.readHomes(profileId: 'p1', userId: 'u1'), isEmpty);
    });

    test('the cache lives under the prefix a reinstall wipes', () {
      expect(DeviceHomeStore.cacheKey('p1'), startsWith('p/'));
    });
  });
}
