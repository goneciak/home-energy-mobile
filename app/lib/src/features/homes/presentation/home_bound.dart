import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/widgets/localized_snack_bar.dart';
import 'package:gi_home/src/features/homes/application/command_guard.dart';
import 'package:gi_home/src/features/homes/application/data_scope.dart';
import 'package:gi_home/src/features/homes/application/permission_providers.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Something that belongs to the home that was active when it opened: a
/// detail, an editor or a dialog with a draft. Once another home is active
/// (switched, or access revoked), or the resource turns out to be of another
/// home, [child] is removed and the app leaves for [leaveTo], saying why. A
/// dialog or sheet (no [leaveTo]) just closes.
///
/// On a GI Core without homes it never does anything.
class HomeBound extends ConsumerStatefulWidget {
  const new({required this.child, this.leaveTo, this.resourceHome, super.key});

  final Widget child;
  final String? leaveTo;

  /// The home of what is shown, when it is known.
  final String? Function(WidgetRef ref)? resourceHome;

  @override
  ConsumerState<HomeBound> createState() => _HomeBoundState();
}

class _HomeBoundState extends ConsumerState<HomeBound> {
  String? _home;
  bool _leaving = false;

  @override
  Widget build(BuildContext context) {
    final home = ref.watch(
      dataScopeProvider.select((scope) => scope.key?.home),
    );
    final resource = widget.resourceHome?.call(ref);
    _home ??= home;
    final foreign =
        (_home != null && home != _home) ||
        (home != null && resource != null && resource != home);
    if (!foreign && !_leaving) return widget.child;
    if (!_leaving) {
      _leaving = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _leave());
    }
    return widget.leaveTo == null
        ? const SizedBox.shrink()
        : const Scaffold(body: SizedBox.shrink());
  }

  void _leave() {
    if (!mounted) return;
    final target = widget.leaveTo;
    if (target == null) {
      final route = ModalRoute.of(context);
      if (route == null || !route.isActive) return;
      final navigator = Navigator.of(context);
      if (route.isCurrent) {
        navigator.pop();
      } else {
        navigator.removeRoute(route);
      }
      return;
    }
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      localizedSnackBar(
        (l10n) => l10n.homesLeftScreen,
        key: const ValueKey('home-left-screen'),
      ),
    );
    GoRouter.of(context).go(target);
  }
}

/// [HomeBound.resourceHome] of device [deviceId], from what was last read.
String? Function(WidgetRef ref) homeOfDevice(String deviceId) =>
    (ref) => ref.watch(deviceHomeIdProvider(deviceId));

/// Tells the user when the home changed under a command whose result was not
/// known.
class AbandonedCommandNotice extends ConsumerWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(commandGuardProvider.select((guard) => guard.abandoned), (
      previous,
      next,
    ) {
      if (next <= (previous ?? 0)) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          key: const ValueKey('home-command-abandoned'),
          // Stays until dismissed: it must not be missed.
          duration: const Duration(days: 1),
          showCloseIcon: true,
          content: Builder(
            builder: (context) => Text(context.l10n.homesCommandAbandoned),
          ),
        ),
      );
    });
    return child;
  }
}
