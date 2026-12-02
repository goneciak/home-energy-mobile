import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/theme/gi_tokens.dart';
import 'package:gi_home/src/core/widgets/section_header.dart';
import 'package:gi_home/src/features/settings/application/settings_providers.dart';
import 'package:gi_home/src/features/settings/domain/update_badge_state.dart';
import 'package:material_ui/material_ui.dart';

/// "Aktualizacje" in Settings for OWNER/ADMIN: whether the last update
/// check found an update, per service, and when it ran. Read-only: updates
/// are installed from the web panel, so nothing here starts anything. Not
/// shown to other roles (the endpoint is never called for them) nor while
/// loading.
class UpdatesCard extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<UpdatesCard> createState() => _UpdatesCardState();
}

class _UpdatesCardState extends ConsumerState<UpdatesCard> {
  @override
  void initState() {
    super.initState();
    // The status is as fresh as the last check, so read it again whenever
    // Settings opens (unless it is being read right now).
    unawaited(
      Future.microtask(() {
        if (!mounted) return;
        if (!ref.read(applianceUpdateStatusProvider).isLoading) {
          ref.invalidate(applianceUpdateStatusProvider);
        }
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final badge = ref.watch(updateBadgeStateProvider);
    final state = badge.value;
    final failed = badge.hasError;
    if (state == null && !failed) return const SizedBox.shrink();
    final tokens = GiTokens.of(context);
    final status = ref.watch(applianceUpdateStatusProvider).value;

    return Column(
      key: const ValueKey('settings-updates'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(l10n.updatesTitle),
        if (failed)
          ListTile(
            key: const ValueKey('settings-updates-error'),
            leading: Icon(Icons.error_outline, color: tokens.warning),
            title: Text(l10n.updatesLoadError),
            trailing: TextButton(
              onPressed: () => ref.invalidate(applianceUpdateStatusProvider),
              child: Text(l10n.updatesRetry),
            ),
          )
        else
          switch (state!) {
            UpdatesUnknown() => ListTile(
              key: const ValueKey('settings-updates-unknown'),
              leading: const Icon(Icons.system_update_outlined),
              title: Text(l10n.updatesUnknown),
              subtitle: Text(l10n.updatesUnknownBody),
            ),
            UpdatesUpToDate(:final checkedAt) => ListTile(
              key: const ValueKey('settings-updates-up-to-date'),
              leading: Icon(Icons.check_circle_outline, color: tokens.teal),
              title: Text(l10n.updatesUpToDate),
              subtitle: Text(l10n.updatesLastCheck(checkedAt.toLocal())),
            ),
            UpdatesAvailable(:final checkedAt, :final services) => Column(
              key: const ValueKey('settings-updates-available'),
              children: [
                ListTile(
                  leading: Icon(Icons.system_update, color: tokens.warning),
                  title: Text(l10n.updatesAvailable),
                  subtitle: Text(l10n.updatesApplianceHeading),
                ),
                for (final service in services)
                  ListTile(
                    dense: true,
                    contentPadding: const EdgeInsetsDirectional.only(
                      start: 72,
                      end: 16,
                    ),
                    title: Text(_serviceLine(l10n, service)),
                  ),
                ListTile(
                  leading: const Icon(Icons.schedule),
                  title: Text(l10n.updatesLastCheck(checkedAt.toLocal())),
                ),
              ],
            ),
          },
        if (!failed &&
            state != null &&
            status?.lastError != null &&
            status!.lastError!.isNotEmpty)
          ListTile(
            key: const ValueKey('settings-updates-last-error'),
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.updatesLastError(status.lastError!)),
          ),
        ListTile(
          leading: const Icon(Icons.language),
          title: Text(l10n.updatesInstallInfo),
        ),
      ],
    );
  }
}

/// "gi-core: wersja 1.4.0 → 1.5.0", or what is known of the versions.
String _serviceLine(AppLocalizations l10n, ServiceUpdateStatus service) {
  final from = _version(service.runningVersion);
  final to = _version(service.availableVersion);
  if (to == null) return l10n.updatesServiceNoVersion(service.service);
  if (from == null) return l10n.updatesServiceNewVersion(service.service, to);
  return l10n.updatesServiceVersions(service.service, from, to);
}

/// A version to show, or `null` when absent or blank.
String? _version(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
