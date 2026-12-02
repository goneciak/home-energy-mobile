import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/data/fetched.dart';
import 'package:gi_home/src/core/data/scope_key.dart';
import 'package:gi_home/src/features/devices/application/device_snapshot.dart';
import 'package:gi_home/src/features/devices/data/device_snapshot_store.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/fixtures.dart';

class MockSecureStorage extends Mock implements FlutterSecureStorage;

/// Persistent device list snapshot (plan §8.3): restore and wipe.
void main() {
  const profile = 'p1';
  late Map<String, String> secrets;
  late MockSecureStorage storage;
  late SecureDeviceSnapshotStore store;
  final savedAt = DateTime(2026, 11, 22, 7, 41);

  DeviceSnapshot snapshotOf(String userId) => DeviceSnapshot(
    userId: userId,
    devices: Fetched(fixtureDevices(), savedAt),
  );

  setUp(() {
    secrets = {};
    storage = MockSecureStorage();
    when(() => storage.read(key: any(named: 'key')))
        .thenAnswer((i) async => secrets[i.namedArguments[#key]]);
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((i) async {
      secrets[i.namedArguments[#key] as String] =
          i.namedArguments[#value] as String;
    });
    when(() => storage.delete(key: any(named: 'key')))
        .thenAnswer((i) async => secrets.remove(i.namedArguments[#key]));
    when(storage.readAll).thenAnswer((_) async => {...secrets});
    store = SecureDeviceSnapshotStore(storage);
  });

  ScopeKey scope(String user, {String instance = profile, String? home}) =>
      ScopeKey(instance: instance, user: user, home: home);

  test('a written snapshot is restored for the same profile and user, '
      'with its age', () async {
    await store.write(scope('u1'), snapshotOf('u1'));

    final restored = await store.read(scope('u1'));

    expect(restored!.devices.fetchedAt, savedAt);
    expect(
      restored.devices.value.map((d) => d.id),
      fixtureDevices().map((d) => d.id),
    );
    expect(await store.read(scope('u2')), isNull);
    expect(await store.read(scope('u1', instance: 'p2')), isNull);
  });

  test('every home has its own snapshot', () async {
    await store.write(scope('u1', home: 'a'), snapshotOf('u1'));

    expect(secrets.keys, {'p/$profile/snap/u1/home/a'});
    expect(await store.read(scope('u1', home: 'a')), isNotNull);
    expect(await store.read(scope('u1', home: 'b')), isNull);
    expect(await store.read(scope('u1')), isNull);
    expect(await store.read(scope('u2', home: 'a')), isNull);
  });

  test('a list saved before homes is read without a home only, and moves '
      'to the new key with the next write', () async {
    secrets['p/$profile/snap/u1'] = jsonEncode(snapshotOf('u1').toJson());

    expect(await store.read(scope('u1', home: 'a')), isNull);
    expect(await store.read(scope('u1')), isNotNull);

    await store.write(scope('u1'), snapshotOf('u1'));

    expect(secrets.keys, {'p/$profile/snap/u1/none'});
    expect(await store.read(scope('u1')), isNotNull);
  });

  test('with homes, lists without a home and of lost homes are discarded; '
      'other accounts keep theirs', () async {
    secrets['p/$profile/snap/u1'] = jsonEncode(snapshotOf('u1').toJson());
    await store.write(scope('u1', home: 'a'), snapshotOf('u1'));
    await store.write(scope('u1', home: 'b'), snapshotOf('u1'));
    secrets['p/$profile/snap/u1/none'] = 'x';
    await store.write(scope('u2', home: 'b'), snapshotOf('u2'));
    await store.write(scope('u10', home: 'b'), snapshotOf('u10'));
    secrets['p/$profile/rt'] = 'cookie';

    await store.retainHomes(profileId: profile, userId: 'u1', homes: {'a'});

    expect(secrets.keys, {
      'p/$profile/snap/u1/home/a',
      'p/$profile/snap/u2/home/b',
      'p/$profile/snap/u10/home/b',
      'p/$profile/rt',
    });
  });

  test(
    'wipe removes every user and home of the profile and nothing else',
    () async {
      await store.write(scope('u1', home: 'a'), snapshotOf('u1'));
      await store.write(scope('u2'), snapshotOf('u2'));
      await store.write(scope('u1', instance: 'p2'), snapshotOf('u1'));
      secrets['p/$profile/rt'] = 'cookie';

      await store.wipe(profile);

      expect(secrets.keys, {'p/$profile/rt', 'p/p2/snap/u1/none'});
    },
  );

  test('an unreadable entry is removed and gives no snapshot', () async {
    secrets[scope('u1').snapshotKey] = '{"v":99}';

    expect(await store.read(scope('u1')), isNull);
    expect(secrets, isEmpty);
  });

  test('storage failures never throw', () async {
    when(() => storage.read(key: any(named: 'key'))).thenThrow(Exception());
    when(storage.readAll).thenThrow(Exception());

    expect(await store.read(scope('u1')), isNull);
    await store.wipe(profile);
    await store.retainHomes(profileId: profile, userId: 'u1', homes: {});
  });

  group('a restored list obeys the one-home rule', () {
    List<DeviceListItem> inHomes(List<String> homes) => [
      for (var i = 0; i < homes.length; i++)
        DeviceListItem.fromJson({
          ...fixtureDevices().first.toJson(),
          'id': 'dev-$i',
          'homeId': homes[i],
        }),
    ];

    DeviceSnapshot snapshotIn(List<String> homes) =>
        DeviceSnapshot(userId: 'u1', devices: Fetched(inHomes(homes), savedAt));

    test('a list of several homes saved by an older build is ignored '
        'without a home', () async {
      secrets['p/$profile/snap/u1'] = jsonEncode(
        snapshotIn(['a', 'b']).toJson(),
      );

      expect(await DeviceSnapshotKeeper(store).restore(scope('u1')), isNull);
    });

    test(
      'a list of one home saved by an older build is still restored',
      () async {
        secrets['p/$profile/snap/u1'] = jsonEncode(
          snapshotIn(['a', 'a']).toJson(),
        );

        final restored = await DeviceSnapshotKeeper(store).restore(scope('u1'));

        expect(restored!.devices.value, hasLength(2));
      },
    );

    test('with a home the list is restored as it was saved', () async {
      const home = ScopeKey(instance: profile, user: 'u1', home: 'a');
      final memory = MemoryDeviceSnapshotStore()
        ..entries[home.snapshotKey] = snapshotIn(['a', 'b']);

      final restored = await DeviceSnapshotKeeper(memory).restore(home);

      expect(restored!.devices.value, hasLength(2));
    });

    test('the same holds for the in-memory store', () async {
      final memory = MemoryDeviceSnapshotStore()
        ..entries['p/$profile/snap/u1'] = snapshotIn(['a', 'b']);

      expect(await DeviceSnapshotKeeper(memory).restore(scope('u1')), isNull);
    });
  });

  test('the keeper skips writing an unchanged list', () async {
    final keeper = DeviceSnapshotKeeper(store);
    final devices = Fetched<List<DeviceListItem>>(fixtureDevices(), savedAt);

    await keeper.save(scope('u1'), devices);
    await keeper.save(scope('u1'), devices);

    verify(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).called(1);

    await keeper.wipe(profile);
    expect(await keeper.restore(scope('u1')), isNull);
  });
}
