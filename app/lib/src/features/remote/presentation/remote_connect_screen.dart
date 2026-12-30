import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/app/router/route_guard.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/theme/gi_tokens.dart';
import 'package:gi_home/src/core/widgets/centered_form.dart';
import 'package:gi_home/src/core/widgets/localized_snack_bar.dart';
import 'package:gi_home/src/core/widgets/message_banner.dart';
import 'package:gi_home/src/features/remote/application/remote_connect_controller.dart';
import 'package:gi_home/src/features/remote/application/remote_providers.dart';
import 'package:gi_home/src/features/remote/presentation/cloud_credentials_fields.dart';
import 'package:gi_home/src/features/remote/presentation/remote_messages.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// "Connect remotely (GI Cloud)": console address and cloud account, the
/// appliance when there are several, then "is this your GI Home?".
class RemoteConnectScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<RemoteConnectScreen> createState() =>
      _RemoteConnectScreenState();
}

class _RemoteConnectScreenState extends ConsumerState<RemoteConnectScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _address;
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void initState() {
    super.initState();
    _address = TextEditingController(
      text: ref.read(consoleAddressStoreProvider).read() ?? '',
    );
  }

  @override
  void dispose() {
    _address.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final controller = ref.read(remoteConnectControllerProvider.notifier);
    await controller.signIn(
      address: _address.text,
      email: _email.text,
      password: _password.text,
    );
    if (!mounted) return;
    final result = ref.read(remoteConnectControllerProvider);
    if (result.candidate != null || result.choices.isNotEmpty) {
      TextInput.finishAutofillContext();
      _password.clear();
    }
  }

  Future<void> _confirm() async {
    final messenger = ScaffoldMessenger.of(context);
    final connected = await ref
        .read(remoteConnectControllerProvider.notifier)
        .confirm();
    if (!mounted) return;
    if (connected) {
      context.go(AppRoutes.home);
    } else if (ref.read(remoteConnectControllerProvider).error == null) {
      messenger.showSnackBar(localizedSnackBar((l10n) => l10n.instancesBusy));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    final state = ref.watch(remoteConnectControllerProvider);
    final error = state.error;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.remoteTitle)),
      body: CenteredForm(
        children: [
          if (error != null) ...[
            MessageBanner(message: remoteErrorMessage(l10n, error)),
            SizedBox(height: tokens.gap),
          ],
          if (state.candidate case final candidate?)
            ..._confirmation(context, candidate, busy: state.busy)
          else if (state.choices.isNotEmpty)
            ..._choices(context, state.choices, busy: state.busy)
          else
            ..._form(context, busy: state.busy),
        ],
      ),
    );
  }

  List<Widget> _form(BuildContext context, {required bool busy}) {
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    return [
      Text(l10n.remoteIntro, style: Theme.of(context).textTheme.bodyLarge),
      SizedBox(height: tokens.gap * 1.5),
      AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const ValueKey('cloud-address'),
                controller: _address,
                enabled: !busy,
                keyboardType: TextInputType.url,
                autocorrect: false,
                enableSuggestions: false,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.remoteAddressLabel,
                  hintText: l10n.remoteAddressHint,
                  prefixIcon: const Icon(Icons.cloud_outlined),
                ),
                validator: (value) {
                  try {
                    parseCloudOrigin(value ?? '');
                    return null;
                  } on FormatException {
                    return l10n.remoteErrorAddress;
                  }
                },
              ),
              SizedBox(height: tokens.gap),
              CloudCredentialsFields(
                email: _email,
                password: _password,
                enabled: !busy,
                onSubmit: () => unawaited(_submit()),
              ),
            ],
          ),
        ),
      ),
      SizedBox(height: tokens.gap * 1.5),
      FilledButton(
        key: const ValueKey('cloud-submit'),
        onPressed: busy ? null : () => unawaited(_submit()),
        child: busy ? const _Spinner() : Text(l10n.remoteSubmit),
      ),
    ];
  }

  List<Widget> _choices(
    BuildContext context,
    List<CloudAppliance> choices, {
    required bool busy,
  }) {
    final l10n = context.l10n;
    final controller = ref.read(remoteConnectControllerProvider.notifier);
    return [
      Text(
        l10n.remoteChooseTitle,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 8),
      if (busy) const LinearProgressIndicator(),
      for (final appliance in choices)
        Card(
          key: ValueKey('cloud-appliance-${appliance.applianceId}'),
          child: ListTile(
            leading: const Icon(Icons.local_fire_department),
            // GI Cloud knows no names, only ids.
            title: Text(appliance.applianceId.substring(0, 8)),
            subtitle: Text(
              appliance.isOwner ? l10n.remoteRoleOwner : l10n.remoteRoleService,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: busy
                ? null
                : () => unawaited(controller.choose(appliance.applianceId)),
          ),
        ),
      TextButton(
        onPressed: busy ? null : controller.reset,
        child: Text(l10n.actionCancel),
      ),
    ];
  }

  List<Widget> _confirmation(
    BuildContext context,
    RemoteCandidate candidate, {
    required bool busy,
  }) {
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final name = candidate.probe.setup.deviceName ?? l10n.appTitle;
    return [
      Text(
        l10n.connectConfirmTitle,
        style: textTheme.titleLarge,
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 8),
      Text(
        l10n.connectConfirmSubtitle(name, candidate.probe.address.authority),
        style: textTheme.titleMedium?.copyWith(color: tokens.textMuted),
        textAlign: TextAlign.center,
      ),
      SizedBox(height: tokens.gap),
      MessageBanner(
        message: l10n.remoteSeparateAccountNote,
        tone: MessageTone.info,
      ),
      const SizedBox(height: 8),
      // At home the app then uses that way by itself.
      MessageBanner(message: l10n.connectCleartextNote, tone: MessageTone.info),
      SizedBox(height: tokens.gap * 1.5),
      FilledButton(
        key: const ValueKey('cloud-confirm'),
        onPressed: busy ? null : () => unawaited(_confirm()),
        child: busy ? const _Spinner() : Text(l10n.connectConfirmYes),
      ),
      const SizedBox(height: 8),
      OutlinedButton(
        onPressed: busy
            ? null
            : ref.read(remoteConnectControllerProvider.notifier).reset,
        child: Text(l10n.actionCancel),
      ),
    ];
  }
}

class _Spinner extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const SizedBox.square(
    dimension: 20,
    child: CircularProgressIndicator(strokeWidth: 2),
  );
}
