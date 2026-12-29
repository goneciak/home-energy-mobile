import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart' show UnreadNotificationsCount;
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/features/account/presentation/account_prompt_host.dart';
import 'package:gi_home/src/features/attention/application/attention_feed_notifier.dart';
import 'package:gi_home/src/features/homes/presentation/home_bound.dart';
import 'package:gi_home/src/features/notifications/application/notifications_providers.dart';
import 'package:gi_home/src/features/notifications/presentation/notifications_host.dart';
import 'package:gi_home/src/features/pairing/presentation/pairing_host.dart';
import 'package:gi_home/src/features/remote/presentation/remote_status_bar.dart';
import 'package:gi_home/src/features/settings/application/settings_providers.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Signed-in shell: tabs Dom, Uwaga and Ustawienia with a bottom
/// [NavigationBar]. The "Uwaga" tab carries the number of entries still
/// reported (plan §15). Prompts after a login are shown over it
/// ([AccountPromptHost]).
class AppShell extends StatelessWidget {
  const new({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: AbandonedCommandNotice(
        child: PairingHost(
          child: AccountPromptHost(
            child: NotificationsHost(child: navigationShell),
          ),
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const RemoteStatusBar(),
          NavigationBar(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: (index) => navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            ),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home),
                label: l10n.navHome,
              ),
              NavigationDestination(
                icon: const AttentionTabIcon(selected: false),
                selectedIcon: const AttentionTabIcon(selected: true),
                label: l10n.navAttention,
              ),
              NavigationDestination(
                icon: const SettingsTabIcon(selected: false),
                selectedIcon: const SettingsTabIcon(selected: true),
                label: l10n.navSettings,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The "Uwaga" tab icon with a badge counting the entries still reported;
/// no badge when there are none. The count is also read out.
class AttentionTabIcon extends ConsumerWidget {
  const new({required this.selected, super.key});

  final bool selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fallback = ref.watch(attentionBadgeCountProvider);
    final count = switch (ref.watch(unreadNotificationsCountProvider)) {
      AsyncData(value: UnreadNotificationsCount(:final unread)) => unread,
      _ => fallback,
    };
    final icon = Icon(
      selected ? Icons.notifications : Icons.notifications_outlined,
    );
    if (count == 0) return icon;
    return Semantics(
      label: context.l10n.attentionBadgeSemantics(count),
      child: Badge(
        key: const ValueKey('attention-badge'),
        label: Text(count > 99 ? '99+' : '$count'),
        child: icon,
      ),
    );
  }
}

/// The "Ustawienia" tab icon with a dot while an appliance update is
/// available (OWNER/ADMIN only). Quiet while the status loads and when it
/// cannot be read: no dot is never a claim that all is up to date.
class SettingsTabIcon extends ConsumerWidget {
  const new({required this.selected, super.key});

  final bool selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final icon = Icon(selected ? Icons.settings : Icons.settings_outlined);
    final available =
        ref.watch(updateBadgeStateProvider).value?.isAvailable ?? false;
    if (!available) return icon;
    return Semantics(
      label: context.l10n.updatesAvailable,
      child: Badge(key: const ValueKey('settings-update-badge'), child: icon),
    );
  }
}
