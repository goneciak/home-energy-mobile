import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/errors/failure_messages.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/widgets/localized_snack_bar.dart';
import 'package:gi_home/src/core/widgets/message_banner.dart';
import 'package:gi_home/src/features/homes/presentation/home_bound.dart';
import 'package:gi_home/src/features/rooms/application/room_actions.dart';
import 'package:gi_home/src/features/rooms/domain/room_form.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the form that creates a room, or renames [room] and changes its
/// description (OWNER and ADMIN; the callers show it to nobody else).
Future<void> showRoomFormDialog(BuildContext context, {Room? room}) =>
    showDialog<void>(
      context: context,
      builder: (context) => HomeBound(child: RoomFormDialog(room: room)),
    );

/// The room form: a name (required, trimmed, at most 120 characters) with
/// one-tap suggestions when creating, and an optional description (at most
/// 500). Save is disabled while the request runs, so it cannot be sent
/// twice. A name that is taken is shown at the field, any other rejection
/// as one message in the form; the dialog stays open for a retry.
class RoomFormDialog extends ConsumerStatefulWidget {
  const new({this.room, super.key});

  /// The room being edited; `null` creates one.
  final Room? room;

  @override
  ConsumerState<RoomFormDialog> createState() => _RoomFormDialogState();
}

class _RoomFormDialogState extends ConsumerState<RoomFormDialog> {
  late final TextEditingController _name = TextEditingController(
    text: widget.room?.name,
  );
  late final TextEditingController _description = TextEditingController(
    text: widget.room?.description,
  );

  bool _submitted = false;
  bool _busy = false;

  /// What the server answered last, kept as the result so its wording is
  /// chosen when it is shown, in the language the app has then.
  RoomWriteResult? _problem;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  void _edited() => setState(() => _problem = null);

  Future<void> _submit() async {
    if (_busy) return;
    setState(() {
      _submitted = true;
      _problem = null;
    });
    if (RoomForm.checkName(_name.text) != null ||
        RoomForm.checkDescription(_description.text) != null) {
      return;
    }
    final room = widget.room;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final actions = ref.read(roomActionsProvider.notifier);
    final name = _name.text.trim();
    setState(() => _busy = true);
    final result = room == null
        ? await actions.create(name, description: _description.text)
        : await actions.update(
            room.id,
            name: name,
            description: _description.text,
          );
    if (!mounted) return;
    switch (result) {
      case RoomWritten(room: final saved):
        navigator.pop();
        final shown = saved?.name ?? name;
        messenger.showSnackBar(
          localizedSnackBar(
            (l10n) => room == null ? l10n.roomsAdded(shown) : l10n.roomsUpdated,
          ),
        );
      case RoomGone():
        navigator.pop();
        messenger.showSnackBar(localizedSnackBar((l10n) => l10n.roomsGone));
      case RoomNameTaken() || RoomRejected() || RoomWriteFailed():
        setState(() {
          _busy = false;
          _problem = result;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(roomActionsProvider);
    final l10n = context.l10n;
    final editing = widget.room != null;
    final nameProblem = _submitted ? RoomForm.checkName(_name.text) : null;
    final descriptionProblem = _submitted
        ? RoomForm.checkDescription(_description.text)
        : null;
    final problem = _problem;
    final nameError = switch ((nameProblem, problem)) {
      (RoomNameProblem.empty, _) => l10n.roomsNameRequired,
      (RoomNameProblem.tooLong, _) => l10n.roomsNameTooLong,
      (null, RoomNameTaken()) => l10n.roomsNameTaken,
      _ => null,
    };
    final formError = switch (problem) {
      RoomRejected() => l10n.roomsFormInvalid,
      RoomWriteFailed(:final error) => failureMessage(l10n, error),
      _ => null,
    };
    final presets = [
      l10n.roomsPresetLivingRoom,
      l10n.roomsPresetKitchen,
      l10n.roomsPresetBedroom,
      l10n.roomsPresetBathroom,
      l10n.roomsPresetGarage,
      l10n.roomsPresetUtility,
    ];
    return AlertDialog(
      title: Text(editing ? l10n.roomsEditTitle : l10n.roomsCreateTitle),
      // A long Polish word must fit the title on the narrowest phone at
      // large text sizes.
      titleTextStyle: Theme.of(context).textTheme.titleMedium,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The field comes first so its error is never scrolled away.
          TextField(
            key: const ValueKey('room-name-field'),
            controller: _name,
            enabled: !_busy,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.sentences,
            maxLength: RoomForm.nameMaxLength,
            maxLengthEnforcement: MaxLengthEnforcement.none,
            onChanged: (_) => _edited(),
            decoration: InputDecoration(
              labelText: l10n.roomsNameLabel,
              hintText: l10n.roomsNameHint,
              errorText: nameError,
              errorMaxLines: 3,
            ),
          ),
          if (!editing) ...[
            const SizedBox(height: 8),
            Text(
              l10n.roomsPresetsLabel,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final preset in presets)
                  ActionChip(
                    label: Text(preset),
                    onPressed: _busy
                        ? null
                        : () {
                            _name.text = preset;
                            _edited();
                          },
                  ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          TextField(
            key: const ValueKey('room-description-field'),
            controller: _description,
            enabled: !_busy,
            minLines: 1,
            maxLines: 4,
            maxLength: RoomForm.descriptionMaxLength,
            maxLengthEnforcement: MaxLengthEnforcement.none,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => _edited(),
            decoration: InputDecoration(
              labelText: l10n.roomsDescriptionLabel,
              hintText: l10n.roomsDescriptionHint,
              errorText: descriptionProblem == null
                  ? null
                  : l10n.roomsDescriptionTooLong,
              errorMaxLines: 3,
            ),
          ),
          if (formError != null) ...[
            const SizedBox(height: 8),
            MessageBanner(
              key: const ValueKey('room-form-error'),
              message: formError,
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          key: const ValueKey('room-form-save'),
          onPressed: _busy ? null : _submit,
          child: _busy
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.roomsSave),
        ),
      ],
    );
  }
}
