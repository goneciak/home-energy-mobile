import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_home/src/features/appliance/data/appliance_profile_store.dart';
import 'package:gi_home/src/features/appliance/data/instance_store.dart';
import 'package:gi_home/src/features/appliance/domain/appliance_profile.dart';
import 'package:gi_home/src/features/appliance/domain/instance_parts.dart';
import 'package:gi_home/src/features/appliance/domain/instance_registry.dart';
import 'package:gi_home/src/features/auth/data/reinstall_marker.dart';
import 'package:gi_home/src/features/auth/data/vault_read_failures.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/test_app.dart';

final ApplianceProfile _second = testProfile.copyWith(
  profileId: 'fedcba9876543210fedcba9876543210',
  label: 'Domek',
  customLabel: 'Działka',
  baseUrl: 'http://192.168.1.30',
  hosts: ['http://192.168.1.30'],
  initializedAt: DateTime.utc(2026, 3, 1, 8),
  lastUserEmail: 'second@gihome.test',
  lastUserId: 'user-2',
  cleartextNoticeShown: true,
);

void main() {
  late SharedPreferencesWithCache prefs;
  late InstanceStore store;

  Future<void> start({ApplianceProfile? legacy}) async {
    prefs = await inMemoryPreferences(profile: legacy);
    store = InstanceStore(prefs);
  }

  bool has(String key) => prefs.containsKey(key);

  test('a clean install has nothing and migrates nothing', () async {
    await start();

    await store.migrate();

    expect(store.read(), InstanceRegistry.empty);
    expect(store.hasStoredData, isFalse);
    expect(has(InstanceStore.key), isFalse);
  });

  test(
    'the single profile becomes the one instance, with the same id',
    () async {
      await start(legacy: testProfile);
      // Readable before the migration wrote anything.
      expect(store.read().active?.profileId, testProfile.profileId);

      await store.migrate();

      expect(has(ApplianceProfileStore.profileKey), isFalse);
      final registry = store.read();
      expect(registry.activeId, testProfile.profileId);
      expect(registry.instances.single.baseUrl, testProfile.baseUrl);
      expect(
        registry.instances.single.initializedAt,
        testProfile.initializedAt,
      );

      // Repeating it changes nothing.
      final stored = prefs.getString(InstanceStore.key);
      await store.migrate();
      expect(prefs.getString(InstanceStore.key), stored);
    },
  );

  const link = RemoteLink(
    cloudOrigin: 'https://console.gi.test',
    applianceId: '3f2b8c1e-9a47-4d52-8e6b-1c0a5f7d2e90',
  );
  const remoteOrigin =
      'https://3f2b8c1e-9a47-4d52-8e6b-1c0a5f7d2e90.remote.gi.test';

  test('a remote instance round-trips next to a home network one', () async {
    await start();
    await store.write(
      InstanceRegistry(
        instances: [testProfile.linkedRemote(link, remoteOrigin), _second],
        activeId: testProfile.profileId,
      ),
    );

    final registry = store.read();

    expect(registry.active?.remote, link);
    expect(registry.active?.remoteUrl, remoteOrigin);
    expect(registry.active?.baseUrl, testProfile.baseUrl);
    expect(registry.byId(_second.profileId)?.remote, isNull);
  });

  test('both ways round-trip; an unreadable link keeps the home one', () async {
    await start();
    final dual = testProfile
        .movedTo(testProfile.baseUrl)
        .linkedRemote(link, remoteOrigin);
    await store.write(InstanceRegistry(instances: [dual]));

    expect(store.read().active, dual);
    final json =
        jsonDecode(prefs.getString(InstanceStore.key)!) as Map<String, Object?>;
    final path =
        ((json['instances']! as List).single as Map)['path']!
            as Map<String, Object?>;
    expect(path['type'], 'lan');

    (path['relay']! as Map)['baseUrl'] = 'https://evil.example';
    await prefs.setString(InstanceStore.key, jsonEncode(json));

    expect(store.read().active?.remote, isNull);
    expect(store.read().active?.baseUrl, testProfile.baseUrl);
  });

  test('linking and moving keep both addresses; the client follows only a '
      'change that needs it', () {
    final dual = testProfile.linkedRemote(link, remoteOrigin);
    final moved = dual.movedTo('http://192.168.1.9:3000');
    final relayOnly = testProfile.copyWith(
      baseUrl: remoteOrigin,
      hosts: [remoteOrigin],
      remote: link,
      remoteUrl: remoteOrigin,
    );

    expect(moved.remoteUrl, remoteOrigin);
    expect(moved.remote, link);
    expect(moved.connection, dual.connection);
    expect(relayOnly.lanHosts, isEmpty);
    final atHome = relayOnly.movedTo(testProfile.baseUrl);
    expect(atHome.isRouted, isTrue);
    expect(atHome.lanHosts, [testProfile.baseUrl]);
    expect(atHome.connection, isNot(relayOnly.connection));
  });

  test('a stored remote path may only name the appliance itself', () {
    for (final baseUrl in [
      'https://evil.example',
      'http://${link.applianceId}.remote.gi.test',
      'https://${link.applianceId}.remote.evil.test',
    ]) {
      expect(
        () => ConnectionPath.fromJson({
          'type': 'remote',
          ...link.toJson(),
          'baseUrl': baseUrl,
        }),
        throwsFormatException,
        reason: baseUrl,
      );
    }
  });

  test('identity and path are stored apart and round-trip', () async {
    await start();
    final registry = InstanceRegistry(
      instances: [testProfile, _second],
      activeId: _second.profileId,
    );

    await store.write(registry);

    final json = jsonDecode(prefs.getString(InstanceStore.key)!) as Map;
    final entry = (json['instances'] as List).last as Map;
    expect(entry['path'], containsPair('type', 'lan'));
    expect(entry['identity'], isNot(contains('baseUrl')));
    expect(store.read().active, _second);
  });

  test('interrupted between writing and removing: finished next time, '
      'without a duplicate', () async {
    await start(legacy: testProfile);
    await store.write(InstanceRegistry(instances: [testProfile, _second]));
    await ApplianceProfileStore(prefs).write(testProfile);

    expect(store.read().instances, hasLength(2));
    await store.migrate();

    expect(has(ApplianceProfileStore.profileKey), isFalse);
    expect(store.read().instances, hasLength(2));
  });

  test(
    'an appliance saved by an older app version in between is kept',
    () async {
      await start();
      await store.write(InstanceRegistry(instances: [testProfile]));
      await ApplianceProfileStore(prefs).write(_second);

      await store.migrate();

      expect(store.read().instances.map((i) => i.profileId), [
        testProfile.profileId,
        _second.profileId,
      ]);
      expect(store.read().activeId, _second.profileId);
    },
  );

  test('broken entries and an unknown active id cost nothing else', () async {
    await start();
    await store.write(InstanceRegistry(instances: [testProfile, _second]));
    final json =
        jsonDecode(prefs.getString(InstanceStore.key)!) as Map<String, Object?>;
    final entries = json['instances']! as List<Object?>;
    await prefs.setString(
      InstanceStore.key,
      jsonEncode({
        ...json,
        'activeId': 'gone',
        'instances': [
          'nonsense',
          {'identity': <String, Object?>{}, 'path': <String, Object?>{}},
          {
            ...entries.first! as Map<String, Object?>,
            'path': {'type': 'something-else'},
          },
          entries.last,
        ],
      }),
    );

    final registry = store.read();

    expect(registry.instances, [_second]);
    expect(registry.activeId, _second.profileId);
  });

  for (final corrupt in ['{', '[]', '{"version":9,"instances":[]}']) {
    test('corrupt data ($corrupt) reads as empty and keeps the marker '
        'check from wiping', () async {
      await start();
      await prefs.setString(InstanceStore.key, corrupt);

      expect(store.read(), InstanceRegistry.empty);
      expect(store.hasStoredData, isTrue);
    });
  }

  test('corrupt new data falls back to the old profile', () async {
    await start(legacy: testProfile);
    await prefs.setString(InstanceStore.key, '{');

    await store.migrate();

    expect(store.read().active?.profileId, testProfile.profileId);
  });

  test('a corrupt old profile alone is left alone', () async {
    await start();
    await prefs.setString(ApplianceProfileStore.profileKey, '{');

    await store.migrate();

    expect(store.read(), InstanceRegistry.empty);
    expect(has(ApplianceProfileStore.profileKey), isTrue);
  });

  test('removing the last instance leaves nothing behind', () async {
    await start(legacy: testProfile);

    await store.write(InstanceRegistry.empty);

    expect(store.hasStoredData, isFalse);
  });

  test(
    'a reinstall wipes every instance entry; an update keeps them',
    () async {
      FlutterSecureStorage.setMockInitialValues({'p/a/rt': '1', 'p/b/at': '2'});
      const storage = FlutterSecureStorage();
      await start();
      await store.write(InstanceRegistry(instances: [testProfile, _second]));

      await ReinstallMarker(
        prefs,
        storage,
      ).check(hasProfile: store.hasStoredData);
      expect(await storage.readAll(), hasLength(2));

      await start();
      await ReinstallMarker(
        prefs,
        storage,
      ).check(hasProfile: store.hasStoredData);
      expect(await storage.readAll(), isEmpty);
    },
  );

  test(
    'vault failures are counted per instance, the old format included',
    () async {
      await start();
      await prefs.setString(
        VaultReadFailures.key,
        jsonEncode({'profileId': 'a', 'count': 2}),
      );
      final a = VaultReadFailures(prefs, profileId: 'a');
      final b = VaultReadFailures(prefs, profileId: 'b');
      expect(a.count, 2);

      await b.increment();
      await a.reset();

      expect(VaultReadFailures(prefs, profileId: 'a').count, 0);
      expect(VaultReadFailures(prefs, profileId: 'b').count, 1);
    },
  );
}
