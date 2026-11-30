import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/automations/domain/automation_describer.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'automations_notifier.g.dart';

/// Whether the signed-in role may use the automation endpoints (OWNER and
/// ADMIN). Nothing in this feature calls GI Core without it, so USER and
/// SERVICE never cause a 403.
@Riverpod(keepAlive: true)
bool automationsAllowed(Ref ref) {
  final role = ref.watch(currentUserProvider.select((user) => user?.role));
  return role != null && GiEndpoints.automationsList.allows(role);
}

/// `GET /automations` (OWNER, ADMIN only; empty and silent otherwise).
/// Every change comes from the server: a row is replaced by the one the
/// `PATCH` answers, a deleted one is removed after the 200.
@riverpod
class AutomationsNotifier extends _$AutomationsNotifier {
  @override
  Future<List<Automation>> build() async {
    final client = ref.watch(giCoreClientProvider);
    if (client == null || !ref.watch(automationsAllowedProvider)) {
      return const [];
    }
    return await client.automations();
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
  Set<String> build() => const {};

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

  Future<AutomationWriteResult> _run(
    String id,
    Future<void> Function(GiCoreClient client) write,
  ) async {
    final client = ref.read(giCoreClientProvider);
    if (state.contains(id) ||
        client == null ||
        !ref.read(automationsAllowedProvider)) {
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
      if (ref.mounted) ref.invalidate(automationsProvider);
      return const AutomationGone();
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
  if (client == null || !ref.watch(automationsAllowedProvider)) return const {};
  try {
    final page = await client.devices();
    final names = <String, EntityInfo>{};
    // Concurrent, and a device whose detail fails is skipped so the names
    // of the others still count.
    final details = await Future.wait(
      page.items.map((device) async {
        try {
          return await client.device(device.id);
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
