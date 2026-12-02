import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_home/src/app/router/route_guard.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/theme/gi_tokens.dart';
import 'package:gi_home/src/features/boiler/application/home_boilers.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// One shortcut on Home for each GI Boiler of the home, to its read-only
/// screen. It shows no reading, no state and no claim about the device's mode
/// or arming (the screen reports those): nothing here could be taken for
/// current or for a control. Nothing at all without a boiler.
class HomeBoilerTiles extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final gap = GiTokens.of(context).gap;
    final boilers = ref.watch(homeBoilersProvider);
    if (boilers.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.fromLTRB(gap, gap, gap, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final boiler in boilers)
            Card(
              key: ValueKey('home-boiler-${boiler.id}'),
              child: ListTile(
                minTileHeight: 56,
                leading: const Icon(Icons.account_tree_outlined),
                title: Text(l10n.boilerEntryTitle),
                subtitle: Text(l10n.homeBoilerSubtitle(boiler.name)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go(AppRoutes.deviceBoiler(boiler.id)),
              ),
            ),
        ],
      ),
    );
  }
}
