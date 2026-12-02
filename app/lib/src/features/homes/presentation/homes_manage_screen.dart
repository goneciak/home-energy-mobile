import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/theme/gi_tokens.dart';
import 'package:gi_home/src/core/widgets/localized_snack_bar.dart';
import 'package:gi_home/src/core/widgets/permission_state.dart';
import 'package:gi_home/src/core/widgets/section_header.dart';
import 'package:gi_home/src/core/widgets/skeleton.dart';
import 'package:gi_home/src/core/widgets/state_views.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/homes/application/home_context_notifier.dart';
import 'package:gi_home/src/features/homes/application/home_management_providers.dart';
import 'package:gi_home/src/features/homes/application/permission_providers.dart';
import 'package:gi_home/src/features/homes/domain/home_context.dart';
import 'package:gi_home/src/features/homes/domain/member_rules.dart';
import 'package:gi_home/src/features/homes/domain/permission_resolver.dart';
import 'package:gi_home/src/features/homes/presentation/accept_invitation_dialog.dart';
import 'package:gi_home/src/features/homes/presentation/home_devices_section.dart';
import 'package:gi_home/src/features/homes/presentation/home_picker.dart';
import 'package:material_ui/material_ui.dart';

/// "Dom i członkowie": the homes of the user with their role, the members of
/// the current home (for its owners), leaving a home and joining one with an
/// invitation token.
///
/// What GI Core does not offer a mobile client is not here: there is no way to
/// invite people, because nothing in the contract tells how the invitation
/// reaches them. Every action is checked by GI Core; the screen only offers
/// what the roles of the user allow and explains what it does not.
class HomesManageScreen extends ConsumerWidget {
  const new({super.key});

  /// Widest the content grows on a tablet.
  static const maxContentWidth = 640.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final homes = ref.watch(homeContextProvider);
    final active = homes.activeHome;
    final list = switch (homes) {
      HomesActive(:final homes) => homes,
      _ => const <HomeSummary>[],
    };

    Future<void> accept() async {
      final messenger = ScaffoldMessenger.of(context);
      final accepted = await showAcceptInvitation(context);
      if (accepted == null) return;
      messenger.showSnackBar(
        localizedSnackBar(
          (l10n) => l10n.inviteAccepted(homeRoleLabel(l10n, accepted.role)),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.homesManageTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: HomesManageScreen.maxContentWidth,
          ),
          child: ListView(
            padding: EdgeInsets.only(bottom: GiTokens.of(context).gap * 2),
            children: [
              if (list.isNotEmpty) ...[
                SectionHeader(l10n.homesManageYourHomes),
                for (final home in list)
                  _HomeTile(
                    key: ValueKey(home.id),
                    home: home,
                    current: home.id == active?.id,
                  ),
              ],
              if (active != null) _MembersSection(home: active),
              if (active != null)
                HomeDevicesSection(
                  key: ValueKey('home-devices-${active.id}'),
                  home: active,
                  homes: list,
                ),
              SectionHeader(l10n.inviteAcceptTitle),
              ListTile(
                key: const ValueKey('accept-invitation'),
                minTileHeight: 56,
                leading: const Icon(Icons.mail_outline),
                title: Text(l10n.inviteAcceptTitle),
                subtitle: Text(l10n.inviteAcceptSubtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => unawaited(accept()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeTile extends ConsumerStatefulWidget {
  const new({required this.home, required this.current, super.key});

  final HomeSummary home;
  final bool current;

  @override
  ConsumerState<_HomeTile> createState() => _HomeTileState();
}

class _HomeTileState extends ConsumerState<_HomeTile> {
  bool _busy = false;

  Future<void> _rename() async {
    final messenger = ScaffoldMessenger.of(context);
    final management = ref.read(homeManagementProvider);
    final home = widget.home;
    final name = await showRenameHome(context, home.name);
    if (name == null || !mounted) return;
    setState(() => _busy = true);
    final failure = await management.rename(home.id, name);
    if (mounted) setState(() => _busy = false);
    messenger.showSnackBar(
      localizedSnackBar(
        (l10n) => failure == null
            ? l10n.homesRenamed
            : homeChangeFailureMessage(l10n, failure),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final home = widget.home;
    final mayRename = ref
        .watch(accessContextProvider)
        .allows(HomeOperation.renameHome, homeId: home.id);
    final tile = ListTile(
      key: ValueKey('manage-home-${home.id}'),
      minTileHeight: 56,
      leading: Icon(widget.current ? Icons.house : Icons.house_outlined),
      title: Text(home.name),
      subtitle: Text(
        [
          l10n.homesYourRole(homeRoleLabel(l10n, home.role)),
          if (widget.current) l10n.homesManageCurrent,
        ].join(' · '),
      ),
      trailing: mayRename
          ? IconButton(
              key: ValueKey('rename-home-${home.id}'),
              icon: const Icon(Icons.edit_outlined),
              tooltip: l10n.homesRenameAction(home.name),
              onPressed: _busy ? null : () => unawaited(_rename()),
            )
          : null,
    );
    // The button stays a target of its own.
    return mayRename ? tile : MergeSemantics(child: tile);
  }
}

/// The members of [home], or why they are not shown, and leaving it.
class _MembersSection extends ConsumerStatefulWidget {
  const new({required this.home});

  final HomeSummary home;

  @override
  ConsumerState<_MembersSection> createState() => _MembersSectionState();
}

class _MembersSectionState extends ConsumerState<_MembersSection> {
  bool _busy = false;

  /// Runs [action] (a write that answers its failure), then says how it
  /// ended. Only one runs at a time.
  Future<void> _run(
    Future<ApiFailure?> Function() action,
    String Function(AppLocalizations l10n) done,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    final failure = await action();
    if (mounted) setState(() => _busy = false);
    messenger.showSnackBar(
      localizedSnackBar(
        (l10n) =>
            failure == null ? done(l10n) : memberFailureMessage(l10n, failure),
      ),
    );
  }

  Future<bool> _confirm({
    required String title,
    required String body,
    required String confirm,
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          scrollable: true,
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              key: const ValueKey('confirm-cancel'),
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(context.l10n.actionCancel),
            ),
            FilledButton(
              key: const ValueKey('confirm-ok'),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(confirm),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _setRole(HomeMember member, HomeRole role) async {
    final l10n = context.l10n;
    if (role == HomeRole.owner) {
      final confirmed = await _confirm(
        title: l10n.membersPromoteTitle(MemberRules.displayName(member)),
        body: l10n.membersPromoteBody,
        confirm: l10n.membersPromoteConfirm,
      );
      if (!confirmed) return;
    }
    await _run(
      () => ref
          .read(homeManagementProvider)
          .changeRole(widget.home.id, member.userId, role),
      (l10n) => l10n.membersRoleChanged,
    );
  }

  Future<void> _remove(HomeMember member) async {
    final l10n = context.l10n;
    final confirmed = await _confirm(
      title: l10n.membersRemoveTitle(MemberRules.displayName(member)),
      body: l10n.membersRemoveBody,
      confirm: l10n.membersRemoveConfirm,
    );
    if (!confirmed) return;
    await _run(
      () => ref
          .read(homeManagementProvider)
          .removeMember(widget.home.id, member.userId, leaving: false),
      (l10n) => l10n.membersRemoved,
    );
  }

  Future<void> _leave(String selfId) async {
    final l10n = context.l10n;
    final confirmed = await _confirm(
      title: l10n.membersLeaveTitle(widget.home.name),
      body: l10n.membersLeaveBody,
      confirm: l10n.membersLeaveConfirm,
    );
    if (!confirmed) return;
    await _run(
      () => ref
          .read(homeManagementProvider)
          .removeMember(widget.home.id, selfId, leaving: true),
      (l10n) => l10n.membersLeft,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final home = widget.home;
    final selfId = ref.watch(currentUserProvider.select((user) => user?.id));
    final access = ref.watch(accessContextProvider);
    final mayLeave = MemberRules.mayLeave(home.role) && selfId != null;

    Widget leaveTile({String? blocked}) => ListTile(
      key: const ValueKey('leave-home'),
      minTileHeight: 56,
      enabled: !_busy && blocked == null,
      leading: const Icon(Icons.logout),
      title: Text(l10n.membersLeave),
      subtitle: blocked == null ? null : Text(blocked),
      onTap: selfId == null ? null : () => unawaited(_leave(selfId)),
    );

    if (!access.allows(HomeOperation.readMembers, homeId: home.id)) {
      // Not an owner: the list is not theirs to read, but leaving is.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(l10n.membersSection(home.name)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              l10n.membersOwnerOnly(home.name),
              key: const ValueKey('members-owner-only'),
            ),
          ),
          if (mayLeave) leaveTile(),
        ],
      );
    }

    final members = ref.watch(homeMembersProvider(home.id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.membersSection(home.name)),
        switch (members) {
          AsyncData(:final value) => _MemberList(
            members: value,
            selfId: selfId,
            busy: _busy,
            onRole: (member, role) => unawaited(_setRole(member, role)),
            onRemove: (member) => unawaited(_remove(member)),
            leaveTile: mayLeave
                ? leaveTile(
                    blocked: MemberRules.isSoleOwner(value, selfId)
                        ? l10n.membersLeaveOnlyOwner
                        : null,
                  )
                : null,
          ),
          AsyncError(:final error) when error is ForbiddenFailure =>
            PermissionState(error: error),
          AsyncError(:final error) => ErrorState(
            error: error,
            onRetry: () => ref.invalidate(homeMembersProvider(home.id)),
          ),
          _ => const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Skeleton(child: SkeletonBlock.card(height: 72)),
          ),
        },
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text(
            l10n.membersInviteUnavailable,
            key: const ValueKey('members-invite-unavailable'),
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: GiTokens.of(context).textMuted),
          ),
        ),
      ],
    );
  }
}

class _MemberList extends StatelessWidget {
  const new({
    required this.members,
    required this.selfId,
    required this.busy,
    required this.onRole,
    required this.onRemove,
    required this.leaveTile,
  });

  final List<HomeMember> members;
  final String? selfId;
  final bool busy;
  final void Function(HomeMember member, HomeRole role) onRole;
  final ValueChanged<HomeMember> onRemove;
  final Widget? leaveTile;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final member in members)
          MergeSemantics(
            child: ListTile(
              key: ValueKey('member-${member.userId}'),
              minTileHeight: 56,
              leading: const Icon(Icons.person_outline),
              title: Text(
                member.userId == selfId
                    ? '${MemberRules.displayName(member)} (${l10n.membersYou})'
                    : MemberRules.displayName(member),
              ),
              subtitle: Text(
                [
                  if (member.fullName != null) member.email,
                  homeRoleLabel(l10n, member.role),
                ].join(' · '),
              ),
              trailing: member.userId == selfId
                  ? null
                  : _MemberMenu(
                      member: member,
                      enabled: !busy,
                      onRole: onRole,
                      onRemove: onRemove,
                    ),
            ),
          ),
        ?leaveTile,
      ],
    );
  }
}

/// The menu value of "remove from home"; the others are roles.
const _removeChoice = 'remove';

class _MemberMenu extends StatelessWidget {
  const new({
    required this.member,
    required this.enabled,
    required this.onRole,
    required this.onRemove,
  });

  final HomeMember member;
  final bool enabled;
  final void Function(HomeMember member, HomeRole role) onRole;
  final ValueChanged<HomeMember> onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopupMenuButton<Object>(
      key: ValueKey('member-menu-${member.userId}'),
      enabled: enabled,
      tooltip: l10n.membersMenu(MemberRules.displayName(member)),
      onSelected: (choice) => switch (choice) {
        final HomeRole role => onRole(member, role),
        _ => onRemove(member),
      },
      itemBuilder: (context) => [
        for (final role in MemberRules.rolesToOffer(member))
          PopupMenuItem(
            key: ValueKey('member-role-${role.name}'),
            value: role,
            child: Text(l10n.membersMakeRole(homeRoleLabel(l10n, role))),
          ),
        PopupMenuItem<Object>(
          key: const ValueKey('member-remove'),
          value: _removeChoice,
          child: Text(l10n.membersRemove),
        ),
      ],
    );
  }
}
