import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/data/scope_key.dart';
import 'package:gi_home/src/features/boiler/domain/boiler_device.dart';
import 'package:gi_home/src/features/pairing/data/pairing_store.dart';
import 'package:gi_home/src/features/pairing/domain/pairing_flow.dart';

import '../../support/test_app.dart';
import 'pairing_fixtures.dart';

void main() {
  test('every claim failure has its own meaning', () {
    expect(
      claimProblemOf(const ApiFailure.routeAbsent()),
      PairingProblem.coreTooOld,
    );
    expect(
      claimProblemOf(
        const ApiFailure.notFound(code: GiErrorCodes.pairingCodeInvalid),
      ),
      PairingProblem.codeInvalid,
    );
    expect(
      claimProblemOf(const ApiFailure.rateLimited()),
      PairingProblem.tooManyAttempts,
    );
    expect(
      claimProblemOf(const ApiFailure.unreachable()),
      PairingProblem.unreachable,
    );
    expect(
      claimProblemOf(const ApiFailure.timeout()),
      PairingProblem.outcomeUnknown,
    );
    expect(
      claimProblemOf(const ApiFailure.server(statusCode: 500)),
      PairingProblem.outcomeUnknown,
    );
    expect(
      claimProblemOf(
        const ApiFailure.server(
          statusCode: 502,
          errorCode: GiErrorCodes.pairingCloudUnreachable,
        ),
      ),
      PairingProblem.cloudUnreachable,
    );
  });

  test('a completed pairing without a device is still waited for', () {
    expect(flowOf(pairing(PairingState.completed)), isA<PairingWaiting>());
    expect(
      flowOf(pairing(PairingState.completed, deviceId: 'd')),
      isA<PairingDone>(),
    );
    expect(flowOf(pairing(PairingState.unknown)), isA<PairingWaiting>());
  });

  test('failure codes say how a pairing ended', () {
    PairingEnd end(PairingState state, String? code) =>
        (flowOf(pairing(state, failureCode: code)) as PairingEnded).end;
    expect(end(PairingState.failed, 'EXPIRED'), PairingEnd.expired);
    expect(end(PairingState.failed, 'SESSION_GONE'), PairingEnd.expired);
    expect(
      end(PairingState.cancelled, 'DEVICE_REFUSED'),
      PairingEnd.refusedOnDevice,
    );
    expect(
      end(PairingState.cancelled, 'CANCELLED_BY_OWNER'),
      PairingEnd.cancelled,
    );
    expect(end(PairingState.failed, 'NEW_CODE'), PairingEnd.generic);
  });

  test('the store keeps one open pairing per scope, for an hour', () async {
    final store = DevicePairingStore(await inMemoryPreferences());
    final at = DateTime.utc(2026, 12, 2, 10);
    const here = ScopeKey(instance: 'p', user: 'u', home: 'home-1');
    const there = ScopeKey(instance: 'p', user: 'u', home: 'home-2');

    await store.write(here, pairing(PairingState.awaitingConfirm), now: at);

    expect(store.read(here, now: at)?.pairingId, 'pairing-1');
    expect(store.read(there, now: at), isNull);
    expect(store.read(here, now: at.add(pairingKeptFor)), isNull);
    await store.write(here, null, now: at);
    expect(store.read(here, now: at), isNull);
  });

  test('a paired GI Boiler is known by model and GI Edge mode', () {
    expect(isPairedGiBoiler('GI Boiler', CommunicationMode.giEdgeV1), isTrue);
    expect(
      isPairedGiBoiler('GI Boiler', CommunicationMode.legacyEsphome),
      isFalse,
    );
    expect(isPairedGiBoiler('gi.room', CommunicationMode.giEdgeV1), isFalse);
  });
}
