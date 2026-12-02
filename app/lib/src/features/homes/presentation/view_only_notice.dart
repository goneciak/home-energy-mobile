import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/theme/gi_tokens.dart';
import 'package:gi_home/src/core/widgets/message_banner.dart';
import 'package:gi_home/src/features/homes/domain/permission_resolver.dart';
import 'package:material_ui/material_ui.dart';

/// Why something is view-only. [instanceRole] is the wording of the screen
/// for a refusal that comes from the account's role on GI Core.
String permissionDenialText(
  AppLocalizations l10n,
  PermissionDenial denial, {
  required String instanceRole,
}) => switch (denial) {
  PermissionDenial.instanceRole => instanceRole,
  PermissionDenial.homeRole => l10n.viewOnlyHomeRole,
  PermissionDenial.unconfirmed => l10n.viewOnlyUnconfirmed,
};

/// A banner saying why the controls around it are missing or disabled.
class ViewOnlyNotice extends StatelessWidget {
  const new({required this.denial, this.padded = true, super.key});

  final PermissionDenial denial;

  /// Whether it keeps the screen's side margins itself.
  final bool padded;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gap = GiTokens.of(context).gap;
    return Padding(
      padding: padded ? EdgeInsets.fromLTRB(gap, 8, gap, 8) : EdgeInsets.zero,
      child: Semantics(
        container: true,
        child: MessageBanner(
          key: const ValueKey('view-only-notice'),
          tone: MessageTone.info,
          message: permissionDenialText(
            l10n,
            denial,
            instanceRole: l10n.lockNotOwnerAdmin,
          ),
        ),
      ),
    );
  }
}
