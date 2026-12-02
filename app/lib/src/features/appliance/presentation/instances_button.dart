import 'dart:async';

import 'package:gi_home/src/app/router/route_guard.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Opens "Moje GI Home" from a screen that stands before the shell.
class InstancesButton extends StatelessWidget {
  const new({this.enabled = true, super.key});

  final bool enabled;

  @override
  Widget build(BuildContext context) => TextButton(
    key: const ValueKey('instances-open'),
    onPressed: enabled
        ? () => unawaited(context.push(AppRoutes.instances))
        : null,
    child: Text(context.l10n.instancesTitle),
  );
}
