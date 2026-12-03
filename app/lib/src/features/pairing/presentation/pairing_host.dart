import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_home/src/features/pairing/application/pairing_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps an open pairing followed up whichever screen of the app is shown,
/// also one remembered from before the app was closed.
class PairingHost extends ConsumerWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(pairingControllerProvider, (_, _) {});
    return child;
  }
}
