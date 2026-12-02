import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/errors/failure_messages.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/features/homes/application/home_management_providers.dart';
import 'package:material_ui/material_ui.dart';

/// The text for a refusal of a member or invitation request: the code of
/// GI Core when the app has words for it, else the general wording.
String memberFailureMessage(AppLocalizations l10n, ApiFailure failure) =>
    switch (failure.code) {
      GiErrorCodes.lastOwner => l10n.membersLastOwner,
      GiErrorCodes.inviteInvalid => l10n.inviteInvalid,
      _ => failureMessage(l10n, failure),
    };

/// Asks for the token of an invitation and joins the home it belongs to.
/// Completes with the answer of GI Core, or `null` when the user cancels.
///
/// The token is a secret: the field does not learn it for suggestions, it is
/// never written anywhere, logged or put in a message, and the controller is
/// disposed with the dialog.
Future<AcceptedInvitation?> showAcceptInvitation(BuildContext context) =>
    showDialog<AcceptedInvitation>(
      context: context,
      builder: (context) => const _AcceptInvitationDialog(),
    );

class _AcceptInvitationDialog extends ConsumerStatefulWidget {
  const new();

  @override
  ConsumerState<_AcceptInvitationDialog> createState() =>
      _AcceptInvitationDialogState();
}

class _AcceptInvitationDialogState
    extends ConsumerState<_AcceptInvitationDialog> {
  final _token = TextEditingController();
  bool _busy = false;
  ApiFailure? _failure;

  @override
  void initState() {
    super.initState();
    _token.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _token.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    final result = await ref
        .read(homeManagementProvider)
        .acceptInvitation(_token.text.trim());
    if (!mounted) return;
    final accepted = result.accepted;
    if (accepted != null) {
      Navigator.of(context).pop(accepted);
      return;
    }
    setState(() {
      _busy = false;
      _failure = result.failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = _failure;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.inviteAcceptTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.inviteTokenHelp),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('invite-token'),
            controller: _token,
            enabled: !_busy,
            autofocus: true,
            autocorrect: false,
            enableSuggestions: false,
            enableIMEPersonalizedLearning: false,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(labelText: l10n.inviteTokenLabel),
            onSubmitted: (_) {
              if (_token.text.trim().isNotEmpty && !_busy) unawaited(_join());
            },
          ),
          if (failure != null) ...[
            const SizedBox(height: 12),
            Semantics(
              liveRegion: true,
              child: Text(
                memberFailureMessage(l10n, failure),
                key: const ValueKey('invite-error'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          key: const ValueKey('invite-cancel'),
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          key: const ValueKey('invite-join'),
          onPressed: _busy || _token.text.trim().isEmpty
              ? null
              : () => unawaited(_join()),
          child: Text(l10n.inviteAcceptConfirm),
        ),
      ],
    );
  }
}
