import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/boiler/application/boiler_providers.dart';
import 'package:gi_home/src/features/boiler/data/boiler_read_source.dart';
import 'package:gi_home/src/features/boiler/domain/boiler_snapshot.dart';
import 'package:gi_home/src/features/boiler/presentation/boiler_labels.dart';
import 'package:gi_home/src/features/homes/application/data_scope.dart';

import '../../support/boiler_fixtures.dart';
import '../../support/fake_core_adapter.dart';

void main() {
  final pl = lookupAppLocalizations(const Locale('pl'));
  final now = boilerNow;

  group('labels', () {
    test('ages: seconds, then the shared wording', () {
      expect(
        boilerAge(pl, now.subtract(const Duration(seconds: 12)), now),
        '12 s temu',
      );
      expect(
        boilerAge(pl, now.add(const Duration(seconds: 5)), now),
        '0 s temu',
      );
      expect(
        boilerAge(pl, now.subtract(const Duration(minutes: 5)), now),
        '5 min temu',
      );
    });

    test('values never become zero', () {
      expect(boilerTemperatureOf(pl, null), '--');
      expect(boilerTemperatureOf(pl, 3.5), '3,5 °C');
      expect(boilerTemperature(pl, BoilerReading.missing), '--');
      expect(boilerSpoken(pl, BoilerReading.missing), 'brak aktualnych danych');
    });

    test('notes of a reading', () {
      final seen = now.subtract(const Duration(seconds: 12));
      final current = BoilerReading(
        state: BoilerReadingState.current,
        value: 1,
        origin: BoilerOrigin.computed,
        lastSeenAt: seen,
      );
      final noOrigin = BoilerReading(
        state: BoilerReadingState.current,
        value: 1,
        lastSeenAt: seen,
      );

      expect(
        boilerReadingNote(pl, current, now, armed: false),
        'obliczone, hipotetyczne · 12 s temu',
      );
      expect(boilerReadingNote(pl, noOrigin, now, armed: false), '12 s temu');
      expect(
        boilerReadingNote(pl, BoilerReading.missing, now, armed: false),
        'brak aktualnych danych',
      );
    });

    test('origin icons differ', () {
      expect({
        for (final o in BoilerOrigin.values) boilerOriginIcon(o),
      }, hasLength(3));
      expect(boilerOriginIcon(null), boilerOriginIcon(BoilerOrigin.measured));
    });

    test('commands, valve, state, supervisor', () {
      expect(boilerCommandLabel(pl, BoilerCommand.unknown, armed: false), '--');
      expect(
        boilerValveLabel(pl, 'open', armed: false),
        'otwieranie (hipotet.)',
      );
      expect(
        boilerValveLabel(pl, 'close', armed: false),
        'zamykanie (hipotet.)',
      );
      expect(
        boilerValveLabel(pl, 'hold', armed: false),
        'bez zmiany (hipotet.)',
      );
      expect(boilerValveLabel(pl, 'x', armed: false), '--');
      expect(boilerValveLabel(pl, null, armed: false), '--');
      expect(boilerStateLabel(pl, null), '--');
      expect({
        for (final s in [
          'OFF',
          'IGNITION',
          'WORKING',
          'SUSTAIN',
          'EXTINCTION',
          'ALARM',
        ])
          boilerStateLabel(pl, s),
      }, hasLength(6));
      expect(boilerStateLabel(pl, 'NEW'), 'NEW');
      expect(boilerSupervisorLabel(pl, null), '--');
      expect({
        for (final s in [
          'ok',
          'feed-limited',
          'suspected-outage',
          'confirmed-outage',
        ])
          boilerSupervisorLabel(pl, s),
      }, hasLength(4));
      expect(boilerSupervisorLabel(pl, 'other'), 'other');
    });

    test('every alarm and warning has its own text', () {
      expect({
        for (final a in BoilerAlarm.values) boilerAlarmLabel(pl, a),
      }, hasLength(BoilerAlarm.values.length));
      expect({
        for (final w in BoilerWarning.values) boilerWarningLabel(pl, w),
      }, hasLength(BoilerWarning.values.length));
    });
  });

  group('read source and providers', () {
    const id = boilerDeviceId;
    late FakeCoreAdapter core;
    late GiCoreClient client;

    setUp(() async {
      core = FakeCoreAdapter({
        'POST /api/v1/auth/login': (_) => jsonReply(
          {'accessToken': 'access', 'expiresIn': 900, 'user': ownerUser},
          headers: {
            'set-cookie': [testSetCookie],
          },
        ),
        'GET /api/v1/devices/$id/boiler/config': (_) => jsonReply({
          'deviceId': id,
          'supported': true,
          'mode': 'SHADOW',
          'revision': 3,
        }),
      });
      client = GiCoreClient.create(
        address: ApplianceAddress.parse('http://gi-home.local'),
        vault: InMemoryTokenVault(),
        clientInfo: const ClientInfo(appVersion: '0.1.0', platform: 'test'),
        httpClientAdapter: core,
        retryBackoff: (_) => Duration.zero,
      );
      await client.login(email: 'a@gihome.test', password: 'Secret123');
    });

    tearDown(() => client.close());

    test('GET only: the source reads the configuration', () async {
      final config = await GiCoreBoilerReadSource(client).config(id);

      expect(config.revision, 3);
      expect(core.requests.last.method, 'GET');
    });

    test('the provider builds the source of the client', () {
      final container = ProviderContainer(
        overrides: [giCoreClientProvider.overrideWithValue(client)],
      );
      addTearDown(container.dispose);

      expect(
        container.read(boilerReadSourceProvider),
        isA<GiCoreBoilerReadSource>(),
      );
    });

    test('without a client nothing is sent and the call fails', () async {
      final container = ProviderContainer(
        overrides: [giCoreClientProvider.overrideWithValue(null)],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(boilerReadSourceProvider).config(id),
        throwsA(isA<StateError>()),
      );
    });

    test('nothing is asked before the home is known', () async {
      final source = FakeBoilerSource(result: boilerConfig());
      final container = ProviderContainer(
        overrides: [
          boilerReadSourceProvider.overrideWithValue(source),
          dataScopeProvider.overrideWithValue(const DataScope(ready: false)),
        ],
      );
      addTearDown(container.dispose);
      container.listen(boilerConfigProvider(id), (_, _) {});

      final state = container.read(boilerConfigProvider(id));
      await container.read(boilerConfigProvider(id).notifier).refresh();

      expect(state.isRefreshing, isTrue);
      expect(state.data, isNull);
      expect(source.calls, isEmpty);
    });

    test('a failed home read is shown, not asked around', () {
      const failure = ApiFailure.unreachable();
      final container = ProviderContainer(
        overrides: [
          boilerReadSourceProvider.overrideWithValue(FakeBoilerSource()),
          dataScopeProvider.overrideWithValue(
            const DataScope(ready: false, failure: failure),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.listen(boilerConfigProvider(id), (_, _) {});

      final state = container.read(boilerConfigProvider(id));

      expect(state.error, failure);
      expect(state.isRefreshing, isFalse);
    });
  });
}
