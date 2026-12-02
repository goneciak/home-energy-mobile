import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/theme/gi_tokens.dart';
import 'package:gi_home/src/core/widgets/localized_snack_bar.dart';
import 'package:gi_home/src/features/appliance/presentation/instances_button.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/homes/application/home_context_notifier.dart';
import 'package:gi_home/src/features/homes/domain/home_context.dart';
import 'package:gi_home/src/features/homes/presentation/accept_invitation_dialog.dart';
import 'package:gi_home/src/features/homes/presentation/home_picker.dart';
import 'package:material_ui/material_ui.dart';

/// Shown after sign-in when the user has several homes and none is chosen
/// yet. The router leaves it as soon as one is.
class HomeSelectionScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final homes = switch (ref.watch(homeContextProvider)) {
      HomesNeedSelection(:final homes) => homes,
      _ => const <HomeSummary>[],
    };
    return _HomeGate(
      title: l10n.homesPickTitle,
      children: [
        Text(l10n.homesPickBody),
        const SizedBox(height: 8),
        HomeChoices(
          homes: homes,
          onSelected: (home) =>
              unawaited(ref.read(homeContextProvider.notifier).select(home.id)),
        ),
      ],
    );
  }
}

/// Shown after sign-in when the account has access to no home.
class NoHomeScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    return _HomeGate(
      title: l10n.homesNoneTitle,
      children: [
        Icon(Icons.no_meeting_room_outlined, size: 48, color: tokens.textMuted),
        SizedBox(height: tokens.gap),
        Text(l10n.homesNoneBody, textAlign: TextAlign.center),
        SizedBox(height: tokens.gap),
        OutlinedButton.icon(
          key: const ValueKey('homes-accept-invitation'),
          onPressed: () => unawaited(_accept(context, ref)),
          icon: const Icon(Icons.mail_outline),
          label: Text(l10n.inviteAcceptTitle),
        ),
      ],
    );
  }
}

/// Joins a home with an invitation token. The new home is picked up by the
/// homes the app reads again; the router then leaves this screen.
Future<void> _accept(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final accepted = await showAcceptInvitation(context);
  if (accepted == null) return;
  messenger.showSnackBar(
    localizedSnackBar(
      (l10n) => l10n.inviteAccepted(homeRoleLabel(l10n, accepted.role)),
    ),
  );
}

/// A screen before the home tabs: its content, then refresh, sign out and
/// the saved appliances. Pull down to refresh as well.
class _HomeGate extends ConsumerWidget {
  const new({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    Future<void> refresh() => ref.read(homeContextProvider.notifier).refresh();

    Future<void> logout() async {
      final messenger = ScaffoldMessenger.of(context);
      final result = await ref.read(authSessionProvider.notifier).logout();
      if (!result.serverSessionEnded) {
        messenger.showSnackBar(
          localizedSnackBar((l10n) => l10n.settingsLogoutLocalOnly),
        );
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(tokens.gap * 1.5),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ...children,
                      SizedBox(height: tokens.gap * 1.5),
                      FilledButton.icon(
                        key: const ValueKey('homes-refresh'),
                        onPressed: refresh,
                        icon: const Icon(Icons.refresh),
                        label: Text(l10n.homesRefresh),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        key: const ValueKey('homes-logout'),
                        onPressed: logout,
                        icon: const Icon(Icons.logout),
                        label: Text(l10n.settingsLogout),
                      ),
                      const SizedBox(height: 8),
                      const InstancesButton(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
