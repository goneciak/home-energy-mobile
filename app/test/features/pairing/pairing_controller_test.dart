import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/data/scope_key.dart';
import 'package:gi_home/src/core/lifecycle/app_foreground.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/homes/application/data_scope.dart';
import 'package:gi_home/src/features/pairing/application/pairing_providers.dart';
import 'package:gi_home/src/features/pairing/data/pairing_store.dart';
import 'package:gi_home/src/features/pairing/domain/pairing_flow.dart';

import '../../support/home_access.dart';
import 'pairing_fixtures.dart';

ScopeKey _key(String home) => ScopeKey(instance: 'p', user: 'u', home: home);

DataScope _scope(String home) => DataScope(key: _key(home), homeId: home);

void main() {
  late FakePairingSource source;
  late MemoryPairingStore store;
  late AppForeground foreground;
  late NotifierProvider<_Scope, DataScope> scope;

  setUp(() {
    source = FakePairingSource();
    store = MemoryPairingStore();
    foreground = AppForeground();
    scope = NotifierProvider(_Scope.new);
  });

  ProviderContainer container({HomeRole role = HomeRole.owner}) {
    final result = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        pairingSourceProvider.overrideWithValue(source),
        pairingStoreProvider.overrideWithValue(store),
        appForegroundProvider.overrideWithValue(foreground),
        clockProvider.overrideWithValue(DateTime.now),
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
        dataScopeProvider.overrideWith((ref) => ref.watch(scope)),
      ],
    )..listen(pairingControllerProvider, (_, _) {});
    return result;
  }

  PairingFlow flow(ProviderContainer c) => c.read(pairingControllerProvider);

  Future<void> claim(ProviderContainer c) => c
      .read(pairingControllerProvider.notifier)
      .claim(code: '4F7K-2PQ9', name: 'Kocioł');

  testWidgets('claims once, polls every 2 s and finishes', (tester) async {
    final c = container();
    final first = claim(c);
    await claim(c);
    await first;
    await tester.pump();

    expect(source.claims, 1);
    expect(flow(c), isA<PairingWaiting>());
    expect(store.entries, hasLength(1));
    final before = source.statuses;
    await tester.pump(const Duration(seconds: 2));
    expect(source.statuses, before + 1);

    source.onStatus = () async =>
        pairing(PairingState.completed, deviceId: 'dev-9');
    await tester.pump(const Duration(seconds: 2));
    expect((flow(c) as PairingDone).deviceId, 'dev-9');
    expect(store.entries, isEmpty);
    final finished = source.statuses;
    await tester.pump(const Duration(seconds: 20));
    expect(source.statuses, finished);
    c.dispose();
  });

  testWidgets('asks nothing in the background', (tester) async {
    final c = container();
    await claim(c);
    await tester.pump();
    foreground.update(AppLifecycleState.paused);
    final before = source.statuses;
    await tester.pump(const Duration(seconds: 30));
    expect(source.statuses, before);
    foreground.update(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 1));
    expect(source.statuses, before + 1);
    c.dispose();
  });

  testWidgets('another home neither sees nor asks; coming back resumes', (
    tester,
  ) async {
    final c = container();
    await claim(c);
    await tester.pump();

    c.read(scope.notifier).change(_scope('home-2'));
    await tester.pump();
    expect(flow(c), isA<PairingForm>());
    final before = source.statuses;
    await tester.pump(const Duration(seconds: 10));
    expect(source.statuses, before);

    c.read(scope.notifier).change(_scope(testHomeId));
    await tester.pump(const Duration(milliseconds: 10));
    await tester.pump(const Duration(milliseconds: 10));
    expect(flow(c), isA<PairingWaiting>());
    expect(source.statuses, greaterThan(before));
    c.dispose();
  });

  testWidgets('a claim answered after the home changed is only remembered', (
    tester,
  ) async {
    final answer = Completer<DevicePairing>();
    source.onClaim = () => answer.future;
    final c = container();
    final sent = claim(c);
    c.read(scope.notifier).change(_scope('home-2'));
    await tester.pump();
    answer.complete(pairing(PairingState.awaitingConfirm));
    await sent;

    expect(flow(c), isA<PairingForm>());
    expect(store.read(_key(testHomeId), now: DateTime.now()), isNotNull);
    expect(store.read(_key('home-2'), now: DateTime.now()), isNull);
    c.dispose();
  });

  testWidgets('a pairing of another home is not adopted', (tester) async {
    source.onClaim = () async =>
        pairing(PairingState.awaitingConfirm, homeId: 'home-2');
    final c = container();
    await claim(c);
    expect((flow(c) as PairingForm).problem, PairingProblem.otherHome);
    expect(store.read(_key('home-2'), now: DateTime.now()), isNotNull);
    c.dispose();
  });

  testWidgets('an unknown outcome is never retried by itself', (tester) async {
    source.onClaim = () async => throw const ApiFailure.timeout();
    final c = container();
    await claim(c);
    await tester.pump(const Duration(minutes: 1));
    expect(source.claims, 1);
    expect((flow(c) as PairingForm).problem, PairingProblem.outcomeUnknown);
    c.dispose();
  });

  testWidgets('a failed poll keeps waiting; a lost pairing ends', (
    tester,
  ) async {
    source.onStatus = () async => throw const ApiFailure.unreachable();
    final c = container();
    await claim(c);
    await tester.pump();
    expect((flow(c) as PairingWaiting).pollFailure, isNotNull);

    source.onStatus = () async =>
        throw const ApiFailure.notFound(code: GiErrorCodes.pairingNotFound);
    await tester.pump(const Duration(seconds: 10));
    expect((flow(c) as PairingEnded).end, PairingEnd.gone);
    expect(store.entries, isEmpty);
    c.dispose();
  });

  testWidgets('cancelling ends; a failed cancel keeps waiting', (tester) async {
    source.onCancel = () async => throw const ApiFailure.timeout();
    final c = container();
    await claim(c);
    await c.read(pairingControllerProvider.notifier).cancel();
    expect((flow(c) as PairingWaiting).cancelFailed, isTrue);
    // The warning outlives the status requests that follow.
    final polled = source.statuses;
    await tester.pump(const Duration(seconds: 5));
    expect(source.statuses, greaterThan(polled));
    expect((flow(c) as PairingWaiting).cancelFailed, isTrue);

    source.onCancel = () async =>
        pairing(PairingState.cancelled, failureCode: 'CANCELLED_BY_OWNER');
    await c.read(pairingControllerProvider.notifier).cancel();
    expect((flow(c) as PairingEnded).end, PairingEnd.cancelled);
    expect(source.cancels, 2);
    c.dispose();
  });

  for (final (name, late)
      in <(String, void Function(Completer<DevicePairing>))>[
        (
          'answer',
          (c) => c.complete(
            pairing(PairingState.cancelled, failureCode: 'CANCELLED_BY_OWNER'),
          ),
        ),
        (
          'proof of an end',
          (c) => c.completeError(
            const ApiFailure.notFound(code: GiErrorCodes.pairingNotFound),
          ),
        ),
        ('failure', (c) => c.completeError(const ApiFailure.timeout())),
      ]) {
    testWidgets('a late cancel $name leaves the next pairing alone', (
      tester,
    ) async {
      final answer = Completer<DevicePairing>();
      source.onCancel = () => answer.future;
      final c = container();
      final controller = c.read(pairingControllerProvider.notifier);
      await claim(c);
      await tester.pump();
      final cancelling = controller.cancel();

      source.onStatus = () async =>
          pairing(PairingState.failed, failureCode: 'DEVICE_REFUSED');
      await tester.pump(const Duration(seconds: 2));
      expect(flow(c), isA<PairingEnded>());
      controller.dismiss();
      source
        ..onClaim = (() async =>
            pairing(PairingState.awaitingConfirm, id: 'pairing-2'))
        ..onStatus = (() async =>
            pairing(PairingState.awaitingConfirm, id: 'pairing-2'));
      await claim(c);
      await tester.pump();

      late(answer);
      await cancelling;

      final waiting = flow(c) as PairingWaiting;
      expect(waiting.pairing.pairingId, 'pairing-2');
      expect(waiting.cancelFailed, isFalse);
      expect(store.entries.values.single.pairingId, 'pairing-2');
      final polled = source.statuses;
      await tester.pump(const Duration(seconds: 2));
      expect(source.statuses, greaterThan(polled));
      c.dispose();
    });
  }

  testWidgets('a late cancel answer does not bring a seen result back', (
    tester,
  ) async {
    final answer = Completer<DevicePairing>();
    source.onCancel = () => answer.future;
    final c = container();
    final controller = c.read(pairingControllerProvider.notifier);
    await claim(c);
    await tester.pump();
    final cancelling = controller.cancel();

    source.onStatus = () async =>
        pairing(PairingState.completed, deviceId: 'dev-9');
    await tester.pump(const Duration(seconds: 2));
    controller.dismiss();
    answer.complete(pairing(PairingState.completed, deviceId: 'dev-9'));
    await cancelling;

    expect(flow(c), isA<PairingForm>());
    c.dispose();
  });

  testWidgets('a member of the home sends nothing', (tester) async {
    final c = container(role: HomeRole.member);
    await claim(c);
    expect(source.claims, 0);
    expect(
      await c.read(deviceUnpairingProvider).unpair('dev-1', homeId: testHomeId),
      isNull,
    );
    expect(source.unpairs, 0);
    c.dispose();
  });

  testWidgets('a remembered pairing is followed up after a restart', (
    tester,
  ) async {
    await store.write(
      _key(testHomeId),
      pairing(PairingState.awaitingConfirm),
      now: DateTime.now(),
    );
    final c = container();
    await tester.pump();
    expect(flow(c), isA<PairingWaiting>());
    expect(source.statuses, 1);
    expect(source.claims, 0);
    c.dispose();
  });
}

class _Scope extends Notifier<DataScope> {
  @override
  DataScope build() => _scope(testHomeId);

  // A method reads better than a setter at the call sites.
  // ignore: use_setters_to_change_properties
  void change(DataScope scope) => state = scope;
}
