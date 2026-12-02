import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/errors/failure_messages.dart';
import 'package:gi_home/src/core/formatting/time_format.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/core/theme/gi_tokens.dart';
import 'package:gi_home/src/core/widgets/localized_snack_bar.dart';
import 'package:gi_home/src/core/widgets/state_views.dart';
import 'package:gi_home/src/core/widgets/status_chip.dart';
import 'package:gi_home/src/features/automations/application/automations_notifier.dart';
import 'package:gi_home/src/features/automations/domain/automation_describer.dart';
import 'package:gi_home/src/features/devices/domain/confirmation_policy.dart';
import 'package:gi_home/src/features/devices/presentation/heating_safety_labels.dart';
import 'package:gi_home/src/features/homes/application/home_context_notifier.dart';
import 'package:gi_home/src/features/homes/application/permission_providers.dart';
import 'package:gi_home/src/features/homes/presentation/home_bound.dart';
import 'package:gi_home/src/features/homes/presentation/view_only_notice.dart';
import 'package:material_ui/material_ui.dart';

/// "Automatyzacje" (plan §4.3, v1.1): the rules of the appliance, each with
/// a plain-language description, its last run and error, an on/off switch
/// and delete. Rules are created and edited in the web panel only.
///
/// OWNER and ADMIN only: for other roles nothing is requested. The switch
/// always shows the server's state; while a write is in flight it is
/// replaced by a progress indicator, and nothing is applied before GI Core
/// answers.
class AutomationsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    final denial = ref.watch(automationsDenialProvider);
    final explains = ref.watch(accessContextProvider).explainsDenials;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.automationsTitle)),
      body: denial != null
          ? Center(
              child: EmptyState(
                icon: Icons.lock_outline,
                title: explains
                    ? permissionDenialText(
                        l10n,
                        denial,
                        instanceRole: l10n.automationsNoAccess,
                      )
                    : l10n.automationsNoAccess,
              ),
            )
          : switch (ref.watch(automationsProvider)) {
              AsyncData(:final value) => RefreshIndicator(
                onRefresh: () {
                  unawaited(ref.read(homeContextProvider.notifier).refresh());
                  return ref.refresh(automationsProvider.future);
                },
                child: ListView(
                  padding: EdgeInsets.all(tokens.gap),
                  children: [
                    Text(
                      l10n.automationsSubtitle,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: tokens.textMuted),
                    ),
                    SizedBox(height: tokens.gap),
                    if (value.isEmpty)
                      Text(
                        l10n.automationsEmpty,
                        key: const ValueKey('automations-empty'),
                      ),
                    for (final rule in value) AutomationCard(rule: rule),
                  ],
                ),
              ),
              AsyncError() => EmptyState(
                icon: Icons.cloud_off_outlined,
                title: l10n.automationsLoadError,
                action: FilledButton.icon(
                  onPressed: () => ref.invalidate(automationsProvider),
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.actionRetry),
                ),
              ),
              _ => const LoadingView(),
            },
    );
  }
}

/// One rule: switch, description, last run, error and recent executions.
class AutomationCard extends ConsumerWidget {
  const new({required this.rule, super.key});

  final Automation rule;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final now = ref.watch(clockProvider)();
    final names = ref.watch(automationEntityNamesProvider).value ?? const {};
    final busy = ref.watch(automationActionsProvider).contains(rule.id);
    final denial = ref.watch(automationManageDenialProvider(rule.homeId));
    final lastRun = rule.lastTriggeredAt;
    final lastError = rule.lastError;
    final state = rule.enabled
        ? l10n.automationsStateOn
        : l10n.automationsStateOff;

    Future<void> toggle(bool enable) async {
      final requirement = ConfirmationPolicy.ofAutomation(enable: enable);
      if (requirement.needsConfirmation) {
        final confirmed = await showAutomationEnableConfirmation(
          context,
          name: rule.name,
          requirement: requirement,
        );
        if (!confirmed || !context.mounted) return;
      }
      final messenger = ScaffoldMessenger.of(context);
      final result = await ref
          .read(automationActionsProvider.notifier)
          .setEnabled(rule.id, enabled: enable);
      messenger.showSnackBar(
        localizedSnackBar(
          (l10n) => switch (result) {
            AutomationWritten() =>
              enable ? l10n.automationsToggledOn : l10n.automationsToggledOff,
            AutomationGone() => l10n.automationsGone,
            AutomationUnavailable() => l10n.automationsUnavailable,
            AutomationWriteFailed(:final error) =>
              _hasOwnMessage(error)
                  ? failureMessage(l10n, error)
                  : l10n.automationsToggleError,
          },
        ),
      );
    }

    Future<void> delete() async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => HomeBound(
          child: AlertDialog(
            title: Text(context.l10n.automationsDeleteTitle),
            content: Text(context.l10n.automationsDeleteBody(rule.name)),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(context.l10n.actionCancel),
              ),
              FilledButton(
                key: const ValueKey('automation-delete-confirm'),
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(context.l10n.automationsDeleteConfirm),
              ),
            ],
          ),
        ),
      );
      if (confirmed != true || !context.mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      final result = await ref
          .read(automationActionsProvider.notifier)
          .delete(rule.id);
      messenger.showSnackBar(
        localizedSnackBar(
          (l10n) => switch (result) {
            AutomationWritten() => l10n.automationsDeleted,
            AutomationGone() => l10n.automationsGone,
            AutomationUnavailable() => l10n.automationsUnavailable,
            AutomationWriteFailed(:final error) =>
              _hasOwnMessage(error)
                  ? failureMessage(l10n, error)
                  : l10n.automationsDeleteError,
          },
        ),
      );
    }

    return Card(
      key: ValueKey('automation-${rule.id}'),
      margin: EdgeInsets.only(bottom: tokens.gap),
      child: Padding(
        padding: EdgeInsets.all(tokens.gap),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    rule.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: 8),
                if (busy)
                  Semantics(
                    label: l10n.automationsSwitchPending,
                    child: const SizedBox(
                      key: ValueKey('automation-pending'),
                      width: 48,
                      height: 48,
                      child: Center(
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    ),
                  )
                else
                  Semantics(
                    label: l10n.automationsSwitchLabel(rule.name, state),
                    child: Switch(
                      key: ValueKey('automation-switch-${rule.id}'),
                      value: rule.enabled,
                      onChanged: denial == null
                          ? (value) => unawaited(toggle(value))
                          : null,
                    ),
                  ),
              ],
            ),
            if (denial != null) ...[
              const SizedBox(height: 4),
              ViewOnlyNotice(denial: denial, padded: false),
            ],
            const SizedBox(height: 4),
            StatusChip(
              label: rule.enabled
                  ? l10n.automationsEnabledBadge
                  : l10n.automationsDisabledBadge,
              icon: rule.enabled
                  ? Icons.check_circle_outline
                  : Icons.pause_circle_outline,
              tone: rule.enabled ? StatusTone.good : StatusTone.neutral,
            ),
            const SizedBox(height: 8),
            Text(
              describeAutomation(l10n, rule, lookup: (id) => names[id]),
              key: ValueKey('automation-text-${rule.id}'),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.automationsLastRun(
                lastRun == null
                    ? l10n.automationsNotRunYet
                    : formatRelativeTime(l10n, lastRun, now),
              ),
              style: textTheme.bodySmall?.copyWith(color: tokens.textMuted),
            ),
            if (lastError != null) ...[
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber, size: 20, color: tokens.warning),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.automationsNeedsAttention(
                            automationErrorText(l10n, lastError),
                          ),
                          key: ValueKey('automation-error-${rule.id}'),
                        ),
                        Text(
                          l10n.automationsErrorCode(lastError),
                          style: GiFonts.monospace(textTheme.bodySmall),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Text(l10n.automationsHistory, style: textTheme.labelLarge),
            const SizedBox(height: 4),
            if (rule.executions.isEmpty)
              Text(
                l10n.automationsNoExecutions,
                style: textTheme.bodySmall?.copyWith(color: tokens.textMuted),
              ),
            for (final execution in rule.executions.take(3))
              Text(
                l10n.automationsExecutionLine(
                  formatRelativeTime(l10n, execution.startedAt, now),
                  _executionResult(l10n, execution),
                ),
                style: textTheme.bodySmall,
              ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                key: ValueKey('automation-delete-${rule.id}'),
                style: TextButton.styleFrom(
                  foregroundColor: tokens.danger,
                  minimumSize: const Size(48, 48),
                ),
                onPressed: busy || denial != null
                    ? null
                    : () => unawaited(delete()),
                icon: const Icon(Icons.delete_outline),
                label: Text(l10n.automationsDeleteAction),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A run's outcome, worded so it never claims the relay switched: a
/// success is "command sent".
String _executionResult(AppLocalizations l10n, AutomationExecution run) =>
    switch (run.status) {
      AutomationExecutionStatus.succeeded => l10n.automationsExecutionSent,
      AutomationExecutionStatus.running => l10n.automationsExecutionRunning,
      AutomationExecutionStatus.failed => l10n.automationsExecutionFailed(
        automationErrorText(l10n, run.errorCode ?? ''),
      ),
      AutomationExecutionStatus.unknown => l10n.automationsExecutionUnknown,
    };

/// Asks before a rule is switched on, naming what it may do.
Future<bool> showAutomationEnableConfirmation(
  BuildContext context, {
  required String name,
  required ConfirmationRequirement requirement,
}) async {
  final confirmed = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => HomeBound(
      child: AutomationEnableSheet(name: name, requirement: requirement),
    ),
  );
  return confirmed ?? false;
}

/// The consequence sheet of enabling a rule.
class AutomationEnableSheet extends StatelessWidget {
  const new({required this.name, required this.requirement, super.key});

  final String name;
  final ConfirmationRequirement requirement;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(tokens.gap, 0, tokens.gap, tokens.gap),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.automationsEnableTitle(name),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: tokens.gap),
            for (final consequence in requirement.consequences)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline, size: 20),
                    const SizedBox(width: 8),
                    Expanded(child: Text(consequenceText(l10n, consequence))),
                  ],
                ),
              ),
            SizedBox(height: tokens.gap),
            FilledButton(
              key: const ValueKey('automation-enable-confirm'),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.automationsEnableConfirm),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.actionCancel),
            ),
          ],
        ),
      ),
    );
  }
}

/// Failures whose own text says more than "the change failed".
bool _hasOwnMessage(Object error) =>
    error is ForbiddenFailure ||
    (error is ApiFailure &&
        error.code == GiErrorCodes.sessionRenewedActionNotRepeated);
