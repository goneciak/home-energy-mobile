import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/appliance/application/instance_connection_manager.dart';
import 'package:gi_home/src/features/appliance/domain/appliance_candidate.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'connect_controller.g.dart';

/// Connect screen flow (plan §9.2): probe an address or pick a candidate
/// the connection ladder found, show the appliance for confirmation, and
/// only then save it. No credentials are sent here.
///
/// State: `AsyncData(null)` idle, `AsyncLoading` probing, `AsyncData(probe)`
/// awaiting confirmation, `AsyncError` with a [FormatException] (bad
/// address) or an [ApiFailure].
@riverpod
class ConnectController extends _$ConnectController {
  @override
  AsyncValue<ProbeResult?> build() => const AsyncData(null);

  Future<void> probe(String rawAddress) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => ref.read(applianceProbeProvider).probe(rawAddress),
    );
    if (ref.mounted) state = result;
  }

  /// A candidate from "Znajdź GI Home" goes to the same confirmation as a
  /// typed address; the ladder has probed it already.
  void pick(ApplianceCandidate candidate) => state = AsyncData(candidate.probe);

  /// Back to address entry ("No, enter another address").
  void reset() => state = const AsyncData(null);

  /// Whether the confirmation of [probe] shows the one-time "not encrypted"
  /// notice (plan §9.4): an `http://` address, and the instance it is saved
  /// in has not shown it yet. A new instance starts over.
  bool showsCleartextNotice(ProbeResult probe) {
    if (!probe.address.isCleartext) return false;
    final known = ref.read(instanceConnectionManagerProvider).matching(probe);
    return known == null || !known.cleartextNoticeShown;
  }

  /// Saves the confirmed appliance and puts it in use; the router then moves
  /// on. Other saved instances stay. Returns `false` when it cannot be done
  /// now because a command is in flight.
  Future<bool> confirm() async {
    final probe = state.value;
    if (probe == null) return false;
    return await ref
        .read(instanceConnectionManagerProvider)
        .connect(probe, cleartextNoticeShown: showsCleartextNotice(probe));
  }
}
