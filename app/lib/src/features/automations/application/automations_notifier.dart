import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/automations/domain/automation_describer.dart';
import 'package:gi_home/src/features/homes/application/data_scope.dart';
import 'package:gi_home/src/features/homes/application/home_context_notifier.dart';
import 'package:gi_home/src/features/homes/application/permission_providers.dart';
import 'package:gi_home/src/features/homes/domain/home_context.dart';
import 'package:gi_home/src/features/homes/domain/one_home.dart';
import 'package:gi_home/src/features/homes/domain/permission_resolver.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'automations_notifier.g.dart';

/// Why the automations are not shown, or `null` when they are: OWNER and
/// ADMIN, with access to the active home on a GI Core with homes. Nothing in
/// this feature calls GI Core without it.
@Riverpod(keepAlive: true)
PermissionDenial? automationsDenial(Ref ref) =>
    ref.watch(accessContextProvider).denial(HomeOperation.readAutomations);

/// Whether the automations may be read.
@Riverpod(keepAlive: true)
bool automationsAllowed(Ref ref) =>
    ref.watch(automationsDenialProvider) == null;

/// Why the rules of home [homeId] may not be switched or deleted, or `null`.
@riverpod
PermissionDenial? automationManageDenial(Ref ref, String? homeId) {
  final access = ref.watch(accessContextProvider);
  return access.denial(HomeOperation.setAutomationEnabled, homeId: homeId) ??
      access.denial(HomeOperation.deleteAutomation, homeId: homeId);
}

/// `GET /automations` (OWNER, ADMIN only; empty and silent otherwise).
/// Every change comes from the server: a row is replaced by the one the
/// `PATCH` answers, a deleted one is removed after the 200.
@riverpod
class AutomationsNotifier extends _$AutomationsNotifier {
  @override
  Future<List<Automation>> build() async {
    final client = ref.watch(giCoreClientProvider);
    // A changed home or role reads the list again, also after a refusal.
    ref.watch(accessContextProvider.select((access) => access.instanceRole));
    ref.watch(
      homeContextProvider.select(
        (homes) => switch (homes) {
          HomesActive() || HomesNeedSelection() || HomesNone() => homes,
          _ => null,
        },
      ),
    );
    final allowed = ref.watch(automationsAllowedProvider);
    final homeId = ref.watch(dataScopeProvider.select((scope) => scope.homeId));
    final held = ref.holdForScope<List<Automation>>();
    final cancel = ref.watch(scopeCancelProvider);
    if (client == null || !allowed) return const [];
    // Nothing is asked before the home is known.
    if (held != null) return await held;
    return ofOneHome(
      await client.automations(homeId: homeId, cancelToken: cancel),
      homeId: homeId,
      homeOf: (rule) => rule.homeId,
    );
  }

  /// Puts the server's [row] in place of the one with its id. The `PATCH`
  /// answer carries no executions, so the ones already shown are kept.
  void applyServerRow(Automation row) {
    final rows = state.value;
    if (rows == null) return;
    state = AsyncData([
      for (final old in rows)
        if (old.id == row.id) row.copyWith(executions: old.executions) else old,
    ]);
  }

  /// Drops the rule the server confirmed deleted.
  void removeRow(String id) {
    final rows = state.value;
    if (rows == null) return;
    state = AsyncData([
      for (final row in rows)
        if (row.id != id) row,
    ]);
  }
}

/// How a rule write ended.
sealed class AutomationWriteResult {
  const new();
}

/// The server confirmed the change.
final class AutomationWritten extends AutomationWriteResult {
  const new();
}

/// `404 AUTOMATION_NOT_FOUND`: the rule is already gone; the list is
/// reloaded.
final class AutomationGone extends AutomationWriteResult {
  const new();
}

/// `404 AUTOMATION_NOT_FOUND` on a GI Core with homes, where it can also
/// mean that the user may no longer do this; the homes and the list were read
/// again.
final class AutomationUnavailable extends AutomationWriteResult {
  const new();
}

/// The write failed (or was not allowed); nothing changed on screen.
final class AutomationWriteFailed extends AutomationWriteResult {
  const new(this.error);

  final Object error;
}

/// The writes of the automations screen: the ids of the rules with a write
/// in flight (their controls are disabled), and the writes themselves.
/// Never retried, queued or optimistic.
@riverpod
class AutomationActions extends _$AutomationActions {
  @override
  Set<String> build() {
    ref.watch(dataScopeProvider.select((scope) => scope.key?.home));
    return const {};
  }

  /// `PATCH /automations/:id/enabled`; ignored while that rule is busy.
  Future<AutomationWriteResult> setEnabled(
    String id, {
    required bool enabled,
  }) => _run(id, (client) async {
    final row = await client.setAutomationEnabled(id, enabled: enabled);
    if (ref.mounted) {
      ref.read(automationsProvider.notifier).applyServerRow(row);
    }
  });

  /// `DELETE /automations/:id`; ignored while that rule is busy.
  Future<AutomationWriteResult> delete(String id) => _run(id, (client) async {
    await client.deleteAutomation(id);
    if (ref.mounted) ref.read(automationsProvider.notifier).removeRow(id);
  });

  /// What an `AUTOMATION_NOT_FOUND` for rule [id] meant. Only a GI Core
  /// without homes, or one that confirms the same access and no longer lists
  /// the rule, lets the app say it was deleted.
  Future<AutomationWriteResult> _explainMissing(
    String id,
    String? homeId,
  ) async {
    if (ref.read(homeContextProvider) is HomesUnsupported) {
      ref.invalidate(automationsProvider);
      return const AutomationGone();
    }
    await ref.read(homeContextProvider.notifier).refresh();
    if (!ref.mounted) return const AutomationUnavailable();
    ref.invalidate(automationsProvider);
    final homes = ref.read(homeContextProvider);
    if (homes is HomesUnsupported) return const AutomationGone();
    if (homes is HomesUnavailable ||
        ref.read(automationManageDenialProvider(homeId)) != null) {
      return const AutomationUnavailable();
    }
    try {
      final rules = await ref.read(automationsProvider.future);
      return rules.any((rule) => rule.id == id)
          ? const AutomationUnavailable()
          : const AutomationGone();
    } on Object {
      return const AutomationUnavailable();
    }
  }

  Future<AutomationWriteResult> _run(
    String id,
    Future<void> Function(GiCoreClient client) write,
  ) async {
    final client = ref.read(giCoreClientProvider);
    final homeId = ref
        .read(automationsProvider)
        .value
        ?.where((rule) => rule.id == id)
        .firstOrNull
        ?.homeId;
    // Checked when the write is sent, with the access as it is now.
    if (state.contains(id) ||
        client == null ||
        !ref.read(automationsAllowedProvider) ||
        ref.read(automationManageDenialProvider(homeId)) != null) {
      return AutomationWriteFailed(StateError('automation write not allowed'));
    }
    state = {...state, id};
    try {
      await write(client);
      return const AutomationWritten();
    } on NotFoundFailure catch (failure) {
      if (failure.code != GiErrorCodes.automationNotFound) {
        return AutomationWriteFailed(failure);
      }
      if (!ref.mounted) return const AutomationGone();
      return await _explainMissing(id, homeId);
    } on Object catch (error) {
      return AutomationWriteFailed(error);
    } finally {
      if (ref.mounted) state = {...state}..remove(id);
    }
  }
}

/// Names and units of the entities rules refer to by id, read best-effort
/// from the device details (`GET /devices`, `GET /devices/:id`) for the
/// descriptions. Empty for other roles and on any failure; rules then
/// name the item as unknown rather than guess.
@riverpod
Future<Map<String, EntityInfo>> automationEntityNames(Ref ref) async {
  final client = ref.watch(giCoreClientProvider);
  final homeId = ref.watch(dataScopeProvider.select((scope) => scope.homeId));
  final held = ref.holdForScope<Map<String, EntityInfo>>();
  final cancel = ref.watch(scopeCancelProvider);
  if (client == null || !ref.watch(automationsAllowedProvider)) return const {};
  if (held != null) return await held;
  try {
    final page = await client.devices(homeId: homeId, cancelToken: cancel);
    // Without a home the list may span several; their names are not mixed.
    ofOneHome(page.items, homeId: homeId, homeOf: (device) => device.homeId);
    final names = <String, EntityInfo>{};
    // Concurrent, and a device whose detail fails is skipped so the names
    // of the others still count.
    final details = await Future.wait(
      page.items.map((device) async {
        try {
          return await client.device(device.id, cancelToken: cancel);
        } on Object {
          return null;
        }
      }),
    );
    for (final detail in details) {
      if (detail == null) continue;
      for (final entity in detail.entities) {
        names[entity.id] = (name: entity.displayName, unit: entity.unit);
      }
    }
    return names;
  } on Object {
    return const {};
  }
}
