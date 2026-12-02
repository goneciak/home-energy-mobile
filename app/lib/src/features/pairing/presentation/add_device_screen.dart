import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/app/router/route_guard.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/theme/gi_tokens.dart';
import 'package:gi_home/src/core/widgets/message_banner.dart';
import 'package:gi_home/src/core/widgets/permission_state.dart';
import 'package:gi_home/src/features/demo/application/demo_mode.dart';
import 'package:gi_home/src/features/devices/application/rooms_notifier.dart';
import 'package:gi_home/src/features/homes/application/permission_providers.dart';
import 'package:gi_home/src/features/pairing/application/pairing_providers.dart';
import 'package:gi_home/src/features/pairing/domain/pairing_flow.dart';
import 'package:gi_home/src/features/pairing/presentation/pairing_labels.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// "Add device": the code shown on the device, a name, the active home and
/// optionally one of its rooms; then waiting until the device is confirmed
/// on its own screen. A finished pairing opens the device.
class AddDeviceScreen extends ConsumerStatefulWidget {
  const new({super.key});

  /// Widest the content grows on a tablet.
  static const maxContentWidth = 640.0;

  @override
  ConsumerState<AddDeviceScreen> createState() => _AddDeviceScreenState();
}

class _AddDeviceScreenState extends ConsumerState<AddDeviceScreen> {
  bool _opening = false;

  void _open(String deviceId) {
    if (_opening) return;
    _opening = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final router = GoRouter.of(context);
      ref.read(pairingControllerProvider.notifier).dismiss();
      router.go(AppRoutes.device(deviceId));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    final flow = ref.watch(pairingControllerProvider);
    final controller = ref.read(pairingControllerProvider.notifier);
    if (flow is PairingDone) _open(flow.deviceId);
    final body = switch (flow) {
      PairingWaiting() => _Waiting(flow),
      PairingDone() => const Center(child: CircularProgressIndicator()),
      PairingEnded(:final end) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MessageBanner(
            tone: MessageTone.warning,
            message: pairingEndText(l10n, end),
          ),
          SizedBox(height: tokens.gap),
          FilledButton(
            key: const ValueKey('pairing-again'),
            onPressed: controller.dismiss,
            child: Text(l10n.pairingAgain),
          ),
        ],
      ),
      PairingForm() =>
        ref.watch(pairingAllowedProvider)
            ? _Form(flow)
            : const PermissionState(),
    };
    return Scaffold(
      appBar: AppBar(title: Text(l10n.pairingTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AddDeviceScreen.maxContentWidth,
          ),
          child: ListView(
            padding: EdgeInsets.all(tokens.gap),
            children: [body],
          ),
        ),
      ),
    );
  }
}

/// The code lives only in this form's controller: it is not restored, saved
/// or put into a route.
class _Form extends ConsumerStatefulWidget {
  const new(this.flow);

  final PairingForm flow;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  final _code = TextEditingController();
  final _name = TextEditingController();
  String? _roomId;

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    final home = ref.watch(accessContextProvider).homes.activeHome;
    final rooms = [
      for (final room in ref.watch(roomsProvider).data?.value ?? const <Room>[])
        if (room.homeId == null || room.homeId == home?.id) room,
    ];
    final roomId = rooms.any((room) => room.id == _roomId) ? _roomId : null;
    final busy = widget.flow.busy;
    final ready =
        !busy &&
        isPairingCodeComplete(_code.text) &&
        isValidPairingName(_name.text);
    final gap = SizedBox(height: tokens.gap);

    void submit() => unawaited(
      ref
          .read(pairingControllerProvider.notifier)
          .claim(code: _code.text, name: _name.text, roomId: roomId),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.pairingIntro),
        if (ref.watch(isDemoProvider)) ...[
          gap,
          MessageBanner(tone: MessageTone.info, message: l10n.pairingDemoHint),
        ],
        gap,
        ListTile(
          key: const ValueKey('pairing-home'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.home_outlined),
          title: Text(l10n.pairingHomeLabel(home?.name ?? '')),
          subtitle: Text(l10n.pairingHomeHint),
        ),
        gap,
        TextField(
          key: const ValueKey('pairing-code'),
          controller: _code,
          enabled: !busy,
          autocorrect: false,
          enableSuggestions: false,
          enableIMEPersonalizedLearning: false,
          textCapitalization: TextCapitalization.characters,
          inputFormatters: const [_CodeFormatter()],
          style: GiFonts.monospace(Theme.of(context).textTheme.titleLarge),
          decoration: InputDecoration(
            labelText: l10n.pairingCodeLabel,
            helperText: l10n.pairingCodeHint,
            helperMaxLines: 10,
          ),
          onChanged: (_) => setState(() {}),
        ),
        gap,
        TextField(
          key: const ValueKey('pairing-name'),
          controller: _name,
          enabled: !busy,
          inputFormatters: [
            LengthLimitingTextInputFormatter(pairingNameMaxLength),
          ],
          decoration: InputDecoration(labelText: l10n.pairingNameLabel),
          onChanged: (_) => setState(() {}),
        ),
        gap,
        DropdownButtonFormField<String?>(
          key: ValueKey('pairing-room-${rooms.length}'),
          initialValue: roomId,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.pairingRoomLabel),
          items: [
            DropdownMenuItem(child: Text(l10n.pairingNoRoom)),
            for (final room in rooms)
              DropdownMenuItem(value: room.id, child: Text(room.name)),
          ],
          onChanged: busy ? null : (value) => setState(() => _roomId = value),
        ),
        if (widget.flow.problem case final problem?) ...[
          gap,
          MessageBanner(
            key: const ValueKey('pairing-problem'),
            tone: MessageTone.warning,
            message: pairingProblemText(l10n, problem),
          ),
        ],
        gap,
        FilledButton(
          key: const ValueKey('pairing-submit'),
          onPressed: ready ? submit : null,
          child: Text(busy ? l10n.pairingSubmitting : l10n.pairingSubmit),
        ),
      ],
    );
  }
}

class _CodeFormatter extends TextInputFormatter {
  const new();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = normalizePairingCode(newValue.text);
    // The cursor stays after as many symbols as it was.
    final cursor = newValue.selection.end;
    final before = cursor < 0
        ? text.length
        : normalizePairingCode(newValue.text.substring(0, cursor)).length;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: before.clamp(0, text.length)),
    );
  }
}

class _Waiting extends ConsumerWidget {
  const new(this.flow);

  final PairingWaiting flow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final pairing = flow.pairing;
    final home = ref.watch(accessContextProvider).homes.activeHome;
    final completing = pairing.state != PairingState.awaitingConfirm;
    final gap = SizedBox(height: tokens.gap);
    return Column(
      key: const ValueKey('pairing-waiting'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LinearProgressIndicator(),
        gap,
        Semantics(
          liveRegion: true,
          child: Text(
            completing ? l10n.pairingFinishingTitle : l10n.pairingConfirmTitle,
            style: textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          [
            if (pairing.deviceLabel.isNotEmpty) pairing.deviceLabel,
            pairing.name,
          ].join(' · '),
          style: textTheme.titleMedium,
        ),
        gap,
        Text(
          completing
              ? l10n.pairingFinishingBody
              : l10n.pairingConfirmBody(home?.name ?? ''),
        ),
        gap,
        Text(l10n.pairingExpiryNote),
        const SizedBox(height: 8),
        Text(l10n.pairingKeepOpenNote),
        if (flow.pollFailure != null) ...[
          gap,
          MessageBanner(
            tone: MessageTone.warning,
            message: l10n.pairingPollFailed,
          ),
        ],
        if (flow.cancelFailed) ...[
          gap,
          MessageBanner(
            tone: MessageTone.warning,
            message: l10n.pairingCancelFailed,
          ),
        ],
        gap,
        OutlinedButton(
          key: const ValueKey('pairing-cancel'),
          onPressed: flow.cancelling
              ? null
              : () => unawaited(
                  ref.read(pairingControllerProvider.notifier).cancel(),
                ),
          child: Text(l10n.pairingCancel),
        ),
      ],
    );
  }
}
