import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/app/router/route_guard.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/theme/gi_tokens.dart';
import 'package:gi_home/src/core/widgets/localized_snack_bar.dart';
import 'package:gi_home/src/features/appliance/application/appliance_profile_notifier.dart';
import 'package:gi_home/src/features/appliance/application/instance_connection_manager.dart';
import 'package:gi_home/src/features/appliance/domain/appliance_profile.dart';
import 'package:gi_home/src/features/appliance/presentation/change_appliance_dialog.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// "Moje GI Home": the appliances saved on this phone. One is in use; a tap
/// puts another one in use with its stored session. Each can be renamed on
/// this phone or removed, and further ones added.
///
/// When the appliance in use changes, or its session ends, the screen leaves
/// for the start and the route guards pick where that is.
class InstancesScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<InstancesScreen> createState() => _InstancesScreenState();
}

class _InstancesScreenState extends ConsumerState<InstancesScreen> {
  /// A removal is running; nothing else may start.
  var _removing = false;

  void _leave() {
    if (mounted) context.go(AppRoutes.home);
  }

  void _busy(ScaffoldMessengerState messenger) {
    messenger.showSnackBar(localizedSnackBar((l10n) => l10n.instancesBusy));
  }

  Future<void> _use(ApplianceProfile instance) async {
    final messenger = ScaffoldMessenger.of(context);
    // Messages about the previous appliance do not follow to the next one.
    // ignore: cascade_invocations, cleared before the switch, used after it.
    messenger.clearSnackBars();
    final switched = await ref
        .read(instanceConnectionManagerProvider)
        .switchTo(instance.profileId);
    if (!switched) _busy(messenger);
  }

  Future<void> _rename(ApplianceProfile instance) async {
    final manager = ref.read(instanceConnectionManagerProvider);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => _RenameDialog(initial: instance.displayName),
    );
    if (name == null) return;
    await manager.rename(instance.profileId, name);
  }

  Future<void> _remove(ApplianceProfile instance) async {
    final active =
        ref.read(applianceProfileProvider)?.profileId == instance.profileId;
    final signedIn = ref.read(authSessionProvider).value is AuthAuthenticated;
    final manager = ref.read(instanceConnectionManagerProvider);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await confirmRemoveInstance(
      context,
      applianceLabel: instance.displayName,
      signOut: !active
          ? RemovalSignOut.attempt
          : signedIn
          ? RemovalSignOut.now
          : RemovalSignOut.none,
    );
    if (!confirmed || !mounted) return;
    setState(() => _removing = true);
    try {
      if (!await manager.remove(instance.profileId)) _busy(messenger);
    } finally {
      if (mounted) setState(() => _removing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    ref
      ..listen(applianceProfileProvider.select((p) => p?.profileId), (_, _) {
        _leave();
      })
      ..listen(currentUserProvider.select((user) => user != null), (was, now) {
        // A removal signs out first; it leaves when the list changes.
        if ((was ?? false) && !now && !_removing) _leave();
      });
    final saved = ref.watch(savedInstancesProvider);
    final activeId = ref.watch(
      applianceProfileProvider.select((p) => p?.profileId),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.instancesTitle)),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(tokens.gap),
          children: [
            if (_removing) ...[
              Semantics(liveRegion: true, child: Text(l10n.instancesRemoving)),
              const SizedBox(height: 8),
              const LinearProgressIndicator(),
              const SizedBox(height: 8),
            ],
            for (final instance in saved.instances)
              _InstanceTile(
                instance: instance,
                active: instance.profileId == activeId,
                onUse: _removing || instance.profileId == activeId
                    ? null
                    : () => unawaited(_use(instance)),
                onRename: _removing ? null : () => unawaited(_rename(instance)),
                onRemove: _removing ? null : () => unawaited(_remove(instance)),
              ),
            SizedBox(height: tokens.gap),
            FilledButton.icon(
              key: const ValueKey('instances-add'),
              onPressed: _removing
                  ? null
                  : () => unawaited(context.push(AppRoutes.findAppliance)),
              icon: const Icon(Icons.add),
              label: Text(l10n.instancesAdd),
            ),
          ],
        ),
      ),
    );
  }
}

enum _InstanceAction { rename, remove }

class _InstanceTile extends StatelessWidget {
  const new({
    required this.instance,
    required this.active,
    required this.onUse,
    required this.onRename,
    required this.onRemove,
  });

  final ApplianceProfile instance;
  final bool active;
  final VoidCallback? onUse;
  final VoidCallback? onRename;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    final details = [
      if (active) l10n.instancesActive,
      if (!instance.isInitialized) l10n.connectCandidateNotSetUp,
      if (instance.remote != null)
        if (instance.hasLan) l10n.remoteAccessLabel else l10n.remoteBadge,
      instance.address.authority,
    ];
    return Card(
      key: ValueKey('instance-${instance.profileId}'),
      child: Semantics(
        selected: active,
        child: ListTile(
          leading: Icon(
            active ? Icons.check_circle : Icons.circle_outlined,
            color: active ? tokens.teal : tokens.textMuted,
          ),
          title: Text(instance.displayName),
          subtitle: Text(details.join(' · ')),
          selected: active,
          onTap: onUse,
          trailing: PopupMenuButton<_InstanceAction>(
            key: ValueKey('instance-menu-${instance.profileId}'),
            tooltip: l10n.instancesOptions(instance.displayName),
            enabled: onRemove != null,
            onSelected: (action) => switch (action) {
              _InstanceAction.rename => onRename?.call(),
              _InstanceAction.remove => onRemove?.call(),
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: _InstanceAction.rename,
                child: Text(l10n.instancesRename),
              ),
              PopupMenuItem(
                value: _InstanceAction.remove,
                child: Text(l10n.instancesRemove),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pops the new name, or nothing when cancelled.
class _RenameDialog extends StatefulWidget {
  const new({required this.initial});

  final String initial;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() => Navigator.of(context).pop(_name.text);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.instancesRenameTitle),
      content: SingleChildScrollView(
        child: TextField(
          controller: _name,
          autofocus: true,
          maxLength: 40,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _save(),
          decoration: InputDecoration(
            labelText: l10n.instancesRenameLabel,
            helperText: l10n.instancesRenameHelper,
            helperMaxLines: 4,
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.instancesRenameSave)),
      ],
    );
  }
}
