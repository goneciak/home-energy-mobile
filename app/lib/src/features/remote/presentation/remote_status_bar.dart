import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/theme/gi_tokens.dart';
import 'package:gi_home/src/features/remote/application/remote_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Marks a remote connection, and names what is wrong with it. Nothing for
/// an instance in the home network.
class RemoteStatusBar extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(activeRemoteStateProvider);
    if (state == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    final (text, icon, color) = switch (state) {
      RemoteAccessState.ready => (
        l10n.remoteBadge,
        Icons.cloud_outlined,
        tokens.teal,
      ),
      RemoteAccessState.signInRequired => (
        l10n.remoteErrorSignInRequired,
        Icons.cloud_off_outlined,
        tokens.warning,
      ),
      RemoteAccessState.accessDenied => (
        l10n.remoteStateAccessDenied,
        Icons.block,
        tokens.danger,
      ),
      RemoteAccessState.applianceOffline => (
        l10n.remoteStateOffline,
        Icons.cloud_off_outlined,
        tokens.warning,
      ),
    };
    return Material(
      key: const ValueKey('remote-status'),
      color: color.withValues(alpha: 0.12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 8),
            Expanded(
              child: Semantics(
                liveRegion: state != RemoteAccessState.ready,
                child: Text(text, style: Theme.of(context).textTheme.bodySmall),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
