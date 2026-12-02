import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/app/router/route_guard.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/theme/gi_tokens.dart';
import 'package:gi_home/src/core/widgets/message_banner.dart';
import 'package:gi_home/src/features/homes/application/command_guard.dart';
import 'package:gi_home/src/features/homes/application/home_context_notifier.dart';
import 'package:gi_home/src/features/homes/domain/home_context.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The user's role in a home, in words.
String homeRoleLabel(AppLocalizations l10n, HomeRole role) => switch (role) {
  HomeRole.owner => l10n.homesRoleOwner,
  HomeRole.member => l10n.homesRoleMember,
  HomeRole.viewer => l10n.homesRoleViewer,
  HomeRole.service => l10n.homesRoleService,
  HomeRole.unknown => l10n.homesRoleUnknown,
};

/// The homes to choose from, each with the user's role.
class HomeChoices extends StatelessWidget {
  const new({
    required this.homes,
    required this.onSelected,
    this.selectedId,
    super.key,
  });

  final List<HomeSummary> homes;
  final String? selectedId;

  /// `null` while the home must not be changed.
  final ValueChanged<HomeSummary>? onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onSelected = this.onSelected;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final home in homes)
          MergeSemantics(
            child: ListTile(
              key: ValueKey('home-choice-${home.id}'),
              minTileHeight: 56,
              selected: home.id == selectedId,
              enabled: onSelected != null,
              leading: Icon(
                home.id == selectedId
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
              ),
              title: Text(home.name),
              subtitle: Text(
                l10n.homesYourRole(homeRoleLabel(l10n, home.role)),
              ),
              onTap: onSelected == null ? null : () => onSelected(home),
            ),
          ),
      ],
    );
  }
}

/// Asks which home to use. A choice of another home leads to Home, so that
/// nothing of the previous one stays open. Not possible while a command is
/// waited for.
Future<void> showHomePicker(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => const HomePickerSheet(),
);

/// The content of [showHomePicker].
class HomePickerSheet extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final gap = GiTokens.of(context).gap;
    final homes = ref.watch(homeContextProvider);
    final blocked = ref.watch(
      commandGuardProvider.select((guard) => guard.pending > 0),
    );
    if (homes is! HomesActive) return const SizedBox.shrink();

    void choose(HomeSummary home) {
      final navigator = Navigator.of(context);
      final router = GoRouter.maybeOf(context);
      final changed = home.id != homes.home.id;
      final notifier = ref.read(homeContextProvider.notifier);
      navigator.pop();
      if (!changed) return;
      router?.go(AppRoutes.home);
      unawaited(notifier.select(home.id));
    }

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(vertical: gap),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: gap, vertical: 8),
            child: Semantics(
              header: true,
              child: Text(
                l10n.homesPickTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ),
          if (blocked)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: gap),
              child: Semantics(
                liveRegion: true,
                child: MessageBanner(
                  key: const ValueKey('home-switch-blocked'),
                  tone: MessageTone.warning,
                  message: l10n.homesSwitchBlocked,
                ),
              ),
            ),
          HomeChoices(
            homes: homes.homes,
            selectedId: homes.home.id,
            onSelected: blocked ? null : choose,
          ),
        ],
      ),
    );
  }
}

/// The active home and the user's role in it, with the switcher when there
/// is more than one. Nothing on a GI Core without homes.
class ActiveHomeTile extends ConsumerWidget {
  const new({super.key});

  /// Whether the tile has anything to show.
  static bool isShown(WidgetRef ref) => ref.watch(
    homeContextProvider.select((homes) => homes.activeHome != null),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final homes = ref.watch(homeContextProvider);
    if (homes is! HomesActive) return const SizedBox.shrink();
    final canSwitch = homes.homes.length > 1;
    return MergeSemantics(
      child: ListTile(
        key: const ValueKey('active-home'),
        minTileHeight: 56,
        leading: const Icon(Icons.house_outlined),
        title: Text(homes.home.name),
        subtitle: Text(
          l10n.homesYourRole(homeRoleLabel(l10n, homes.home.role)),
        ),
        trailing: canSwitch
            ? Icon(Icons.swap_horiz, semanticLabel: l10n.homesSwitch)
            : null,
        onTap: canSwitch ? () => unawaited(showHomePicker(context)) : null,
      ),
    );
  }
}
