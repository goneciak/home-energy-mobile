import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_home/src/app/router/route_guard.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/theme/gi_tokens.dart';
import 'package:gi_home/src/core/widgets/centered_form.dart';
import 'package:gi_home/src/core/widgets/message_banner.dart';
import 'package:gi_home/src/features/appliance/application/appliance_profile_notifier.dart';
import 'package:gi_home/src/features/appliance/presentation/instances_button.dart';
import 'package:gi_home/src/features/remote/application/cloud_sign_in_controller.dart';
import 'package:gi_home/src/features/remote/presentation/cloud_credentials_fields.dart';
import 'package:gi_home/src/features/remote/presentation/remote_messages.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// "GI Cloud sign-in expired": stands before the app while the remote
/// instance in use has no valid cloud token. Signing in returns to the app.
class CloudSignInScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<CloudSignInScreen> createState() => _CloudSignInScreenState();
}

class _CloudSignInScreenState extends ConsumerState<CloudSignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final ok = await ref
        .read(cloudSignInControllerProvider.notifier)
        .submit(email: _email.text, password: _password.text);
    if (!ok) return;
    TextInput.finishAutofillContext();
    // Opened by the user over another screen: back to it.
    if (mounted && context.canPop()) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final profile = ref.watch(applianceProfileProvider);
    final submission = ref.watch(cloudSignInControllerProvider);
    final busy = submission.isLoading;
    final error = busy ? null : submission.error;
    final console = Uri.tryParse(profile?.remote?.cloudOrigin ?? '')?.host;
    return Scaffold(
      body: CenteredForm(
        children: [
          Icon(Icons.cloud_off_outlined, size: 48, color: tokens.textMuted),
          SizedBox(height: tokens.gap),
          Text(
            l10n.remoteSignInTitle,
            style: textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: tokens.gap),
          Text(
            l10n.remoteSignInBody(profile?.displayName ?? '', console ?? ''),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: tokens.gap * 1.5),
          if (error != null) ...[
            MessageBanner(message: remoteErrorMessage(l10n, error)),
            SizedBox(height: tokens.gap),
          ],
          AutofillGroup(
            child: Form(
              key: _formKey,
              child: CloudCredentialsFields(
                email: _email,
                password: _password,
                enabled: !busy,
                onSubmit: () => unawaited(_submit()),
              ),
            ),
          ),
          SizedBox(height: tokens.gap * 1.5),
          FilledButton(
            key: const ValueKey('cloud-submit'),
            onPressed: busy ? null : () => unawaited(_submit()),
            child: busy
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.remoteSubmit),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: busy
                ? null
                : () => unawaited(context.push(AppRoutes.findAppliance)),
            icon: const Icon(Icons.wifi),
            label: Text(l10n.remoteUseHomeNetwork),
          ),
          InstancesButton(enabled: !busy),
        ],
      ),
    );
  }
}
