import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/theme/gi_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// E-mail and password of the GI Cloud account, for the system autofill.
class CloudCredentialsFields extends StatefulWidget {
  const new({
    required this.email,
    required this.password,
    required this.enabled,
    required this.onSubmit,
    super.key,
  });

  final TextEditingController email;
  final TextEditingController password;
  final bool enabled;
  final VoidCallback onSubmit;

  @override
  State<CloudCredentialsFields> createState() => _CloudCredentialsFieldsState();
}

class _CloudCredentialsFieldsState extends State<CloudCredentialsFields> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          key: const ValueKey('cloud-email'),
          controller: widget.email,
          enabled: widget.enabled,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.username, AutofillHints.email],
          autocorrect: false,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: l10n.remoteEmailLabel,
            prefixIcon: const Icon(Icons.alternate_email),
          ),
          validator: (value) =>
              (value ?? '').contains('@') ? null : l10n.loginEmailInvalid,
        ),
        SizedBox(height: tokens.gap),
        TextFormField(
          key: const ValueKey('cloud-password'),
          controller: widget.password,
          enabled: widget.enabled,
          obscureText: _obscure,
          autofillHints: const [AutofillHints.password],
          autocorrect: false,
          enableSuggestions: false,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: l10n.remotePasswordLabel,
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              tooltip: _obscure
                  ? l10n.loginShowPassword
                  : l10n.loginHidePassword,
              icon: Icon(
                _obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
          ),
          validator: (value) =>
              (value ?? '').isEmpty ? l10n.loginPasswordRequired : null,
          onFieldSubmitted: (_) => widget.onSubmit(),
        ),
      ],
    );
  }
}
