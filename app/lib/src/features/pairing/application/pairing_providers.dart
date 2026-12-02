import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/data/scope_key.dart';
import 'package:gi_home/src/core/lifecycle/app_foreground.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/core/polling/foreground_poller.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/boiler/application/home_boilers.dart';
import 'package:gi_home/src/features/demo/application/demo_mode.dart';
import 'package:gi_home/src/features/devices/application/device_detail_notifier.dart';
import 'package:gi_home/src/features/devices/application/device_list_notifier.dart';
import 'package:gi_home/src/features/devices/application/rooms_notifier.dart';
import 'package:gi_home/src/features/homes/application/command_guard.dart';
import 'package:gi_home/src/features/homes/application/data_scope.dart';
import 'package:gi_home/src/features/homes/application/home_access_doubts.dart';
import 'package:gi_home/src/features/homes/application/permission_providers.dart';
import 'package:gi_home/src/features/homes/domain/permission_resolver.dart';
import 'package:gi_home/src/features/pairing/data/pairing_source.dart';
import 'package:gi_home/src/features/pairing/data/pairing_store.dart';
import 'package:gi_home/src/features/pairing/domain/pairing_flow.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'pairing_providers.g.dart';

/// How often an open pairing is asked about.
const pairingPollInterval = Duration(seconds: 2);

/// The pairing endpoints of the saved appliance; `null` without a client.
@Riverpod(keepAlive: true)
PairingSource? pairingSource(Ref ref) {
  try {
    final client = ref.watch(giCoreClientProvider);
    return client == null ? null : GiCorePairingSource(client);
  } on Object {
    // A screen hosted on its own has no saved appliance.
    return null;
  }
}

/// Where the open pairing is remembered: the phone, or memory in demo mode.
@Riverpod(keepAlive: true)
PairingStore pairingStore(Ref ref) {
  if (ref.watch(demoModeProvider) != null) return MemoryPairingStore();
  try {
    return DevicePairingStore(ref.watch(sharedPreferencesProvider));
  } on Object {
    return MemoryPairingStore();
  }
}

/// Whether "Add device" is offered: a GI Core with homes and the right to
/// manage the devices of the active one.
@Riverpod(keepAlive: true)
bool pairingAllowed(Ref ref) {
  final access = ref.watch(accessContextProvider);
  return access.homes.activeHome != null &&
      access.allows(HomeOperation.pairDevice);
}

/// Whether a device of home [homeId] may be unpaired.
@Riverpod(keepAlive: true)
bool unpairAllowed(Ref ref, String? homeId) {
  final access = ref.watch(accessContextProvider);
  return access.homes.support == HomeSupport.supported &&
      access.allows(HomeOperation.unpairDevice, homeId: homeId);
}

/// Forgets what was read about devices and rooms after pairing or unpairing
/// [deviceId] and reads again what is shown. Never throws.
Future<void> _reloadAfter(Ref ref, String deviceId) async {
  try {
    ref.read(giCoreClientProvider)?.clearResponseCache();
    ref.invalidate(giBoilerRegistryProvider);
    await Future.wait([
      if (ref.read(deviceListProvider.exists))
        ref.read(deviceListProvider.notifier).refresh(),
      if (ref.read(roomsProvider.exists))
        ref.read(roomsProvider.notifier).refresh(),
      if (ref.read(deviceDetailProvider(deviceId).exists))
        ref.read(deviceDetailProvider(deviceId).notifier).refresh(),
    ]);
  } on Object {
    // The next poll catches up.
  }
}

/// "Add device" for the active home.
///
/// The claim is sent once and never retried. An open pairing is asked about
/// every [pairingPollInterval] while the app is in the foreground and its
/// home is the active one, whichever screen is shown: GI Core finishes it
/// only when asked. It belongs to the appliance, account and home it was
/// claimed for; answers that arrive after one of those changed are only
/// remembered for that scope, never shown in another.
@Riverpod(keepAlive: true)
class PairingController extends _$PairingController {
  ForegroundPoller? _poller;
  CancelToken? _cancelToken;
  int _generation = 0;

  @override
  PairingFlow build() {
    final scope = ref.watch(
      dataScopeProvider.select((s) => (key: s.key, ready: s.ready)),
    );
    final source = ref.watch(pairingSourceProvider);
    _generation++;
    final cancelToken = _cancelToken = CancelToken();
    ref.onDispose(() {
      cancelToken.cancel();
      _poller?.dispose();
      _poller = null;
    });
    final key = scope.key;
    if (key?.home == null) return const PairingForm();
    final remembered = ref
        .watch(pairingStoreProvider)
        .read(key!, now: ref.read(clockProvider)());
    if (remembered == null) return const PairingForm();
    if (scope.ready && source != null) _follow();
    return PairingWaiting(remembered);
  }

  /// Claims [code] (as [normalizePairingCode] returns it) for the active
  /// home. Ignored while a claim is on the wire or a pairing is open.
  Future<void> claim({
    required String code,
    required String name,
    String? roomId,
  }) async {
    final current = state;
    if (current is PairingWaiting || (current is PairingForm && current.busy)) {
      return;
    }
    final source = ref.read(pairingSourceProvider);
    final scope = ref.read(dataScopeProvider);
    final key = scope.key;
    final homeId = scope.homeId;
    if (source == null ||
        key == null ||
        homeId == null ||
        !scope.ready ||
        !ref.read(pairingAllowedProvider)) {
      state = const PairingForm(problem: PairingProblem.forbidden);
      return;
    }
    final generation = _generation;
    final store = ref.read(pairingStoreProvider);
    final now = ref.read(clockProvider);
    final doubts = ref.read(homeAccessDoubtsProvider.notifier);
    final release = ref.read(commandGuardProvider.notifier).hold();
    state = const PairingForm(busy: true);
    try {
      final pairing = await source.claim(
        code: code,
        name: name,
        homeId: homeId,
        roomId: roomId,
      );
      final owner = ScopeKey(
        instance: key.instance,
        user: key.user,
        home: pairing.homeId,
      );
      final next = flowOf(pairing);
      // Remembered first, for the scope it belongs to, so that a pairing
      // whose home was left meanwhile is not abandoned.
      if (next is PairingWaiting) {
        await store.write(owner, pairing, now: now());
      }
      if (!ref.mounted) return;
      if (generation != _generation) {
        // The same scope again: read what was just remembered.
        if (ref.read(dataScopeProvider).key == owner) ref.invalidateSelf();
        return;
      }
      if (pairing.homeId != homeId) {
        state = const PairingForm(problem: PairingProblem.otherHome);
        return;
      }
      state = next;
      if (next is PairingWaiting) _follow();
      if (next is PairingDone) unawaited(_reloadAfter(ref, next.deviceId));
    } on ApiFailure catch (failure) {
      if (!ref.mounted) return;
      doubts.report(failure);
      if (generation == _generation) {
        state = PairingForm(problem: claimProblemOf(failure));
      }
    } on Object {
      if (ref.mounted && generation == _generation) {
        state = const PairingForm(problem: PairingProblem.generic);
      }
    } finally {
      release();
    }
  }

  /// Cancels the open pairing. Should GI Core have finished it meanwhile,
  /// that is what is shown.
  Future<void> cancel() async {
    final current = state;
    final source = ref.read(pairingSourceProvider);
    if (current is! PairingWaiting || current.cancelling || source == null) {
      return;
    }
    final stale = _staleAfter(current);
    final release = ref.read(commandGuardProvider.notifier).hold();
    state = current.copy(cancelling: true, cancelFailed: false);
    try {
      final pairing = await source.cancel(current.pairing.pairingId);
      if (!stale()) await _apply(pairing);
    } on ApiFailure catch (failure) {
      if (stale()) return;
      final end = endProvenBy(failure);
      if (end != null) {
        await _finish(PairingEnded(end));
      } else if (state case final PairingWaiting waiting) {
        state = waiting.copy(cancelling: false, cancelFailed: true);
      }
    } finally {
      release();
    }
  }

  /// Back to an empty form once a result was seen.
  void dismiss() {
    if (state is! PairingWaiting) state = const PairingForm();
  }

  /// Asks about the open pairing now.
  Future<void> refresh() => _poller?.refresh() ?? Future.value();

  void _follow() {
    _poller?.dispose();
    final poller = _poller = ForegroundPoller(
      foreground: ref.read(appForegroundProvider),
      interval: pairingPollInterval,
      backoff: const [
        pairingPollInterval,
        Duration(seconds: 4),
        Duration(seconds: 8),
      ],
      maxJitter: Duration.zero,
      now: ref.read(clockProvider),
      task: _poll,
    );
    // After the build that may have called this has set the state.
    scheduleMicrotask(() {
      if (identical(poller, _poller)) poller.start();
    });
  }

  Future<void> _poll() async {
    final current = state;
    final source = ref.read(pairingSourceProvider);
    if (current is! PairingWaiting || source == null) {
      _poller?.halt();
      return;
    }
    final stale = _staleAfter(current);
    try {
      final pairing = await source.status(
        current.pairing.pairingId,
        cancelToken: _cancelToken,
      );
      if (!stale()) await _apply(pairing);
    } on ApiFailure catch (failure) {
      if (stale() || failure is CancelledFailure) return;
      ref.read(homeAccessDoubtsProvider.notifier).report(failure);
      final end = endProvenBy(failure);
      if (end != null) {
        await _finish(PairingEnded(end));
        return;
      }
      state = (state as PairingWaiting).copy(pollFailure: () => failure);
      rethrow;
    }
  }

  /// Whether an answer about [asked] came too late to be shown: the scope
  /// changed, or that pairing is no longer the one waited for.
  bool Function() _staleAfter(PairingWaiting asked) {
    final generation = _generation;
    return () =>
        !ref.mounted ||
        generation != _generation ||
        switch (state) {
          PairingWaiting(:final pairing) =>
            pairing.pairingId != asked.pairing.pairingId,
          _ => true,
        };
  }

  /// Shows what GI Core answered about the pairing waited for. How a cancel
  /// request stands is kept: only another one changes that.
  Future<void> _apply(DevicePairing pairing) async {
    final next = flowOf(pairing);
    if (next is! PairingWaiting) {
      await _finish(next);
      return;
    }
    final waiting = state;
    state = waiting is PairingWaiting
        ? next.copy(
            cancelling: waiting.cancelling,
            cancelFailed: waiting.cancelFailed,
          )
        : next;
  }

  Future<void> _finish(PairingFlow result) async {
    _poller?.halt();
    final key = ref.read(dataScopeProvider).key;
    final store = ref.read(pairingStoreProvider);
    final now = ref.read(clockProvider)();
    state = result;
    if (key != null) await store.write(key, null, now: now);
    if (result is PairingDone && ref.mounted) {
      await _reloadAfter(ref, result.deviceId);
    }
  }
}

/// How unpairing ended.
typedef UnpairOutcome = ({DeviceUnpairResult? result, ApiFailure? failure});

/// Unpairing a device.
@Riverpod(keepAlive: true)
DeviceUnpairing deviceUnpairing(Ref ref) => DeviceUnpairing._(ref);

final class DeviceUnpairing {
  new _(this._ref);

  final Ref _ref;
  final _running = <String>{};

  /// Sends the unpairing of [deviceId] of home [homeId] once. `null` when it
  /// is not allowed or already running, and nothing was sent.
  Future<UnpairOutcome?> unpair(String deviceId, {String? homeId}) async {
    final source = _ref.read(pairingSourceProvider);
    if (source == null ||
        !_ref.read(unpairAllowedProvider(homeId)) ||
        !_running.add(deviceId)) {
      return null;
    }
    final release = _ref.read(commandGuardProvider.notifier).hold();
    try {
      final result = await source.unpair(deviceId);
      await _reloadAfter(_ref, deviceId);
      return (result: result, failure: null);
    } on ApiFailure catch (failure) {
      _ref.read(homeAccessDoubtsProvider.notifier).report(failure);
      if (leavesOutcomeUnknown(failure)) await _reloadAfter(_ref, deviceId);
      return (result: null, failure: failure);
    } finally {
      _running.remove(deviceId);
      release();
    }
  }
}
