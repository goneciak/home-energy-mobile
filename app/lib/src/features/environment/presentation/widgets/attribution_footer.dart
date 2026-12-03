import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/core/theme/gi_tokens.dart';
import 'package:gi_home/src/features/demo/application/demo_mode.dart';
import 'package:material_ui/material_ui.dart';

/// Credits the provider of the data above it, with a link. Not shown in
/// demo mode, whose data comes from no provider.
class AttributionFooter extends ConsumerWidget {
  const new({
    required this.text,
    required this.linkLabel,
    required this.url,
    super.key,
  });

  final String text;
  final String linkLabel;
  final Uri url;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (_isDemo(ref)) return const SizedBox.shrink();
    final tokens = GiTokens.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: tokens.textMuted),
          ),
          Semantics(
            link: true,
            child: TextButton(
              onPressed: () =>
                  unawaited(ref.read(externalUrlOpenerProvider)(url)),
              child: Text(linkLabel),
            ),
          ),
        ],
      ),
    );
  }

  static bool _isDemo(WidgetRef ref) {
    try {
      return ref.watch(demoModeProvider) != null;
    } on Object {
      // A screen hosted on its own is not in demo mode.
      return false;
    }
  }
}
