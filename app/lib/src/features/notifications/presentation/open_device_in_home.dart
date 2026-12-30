import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_home/src/app/router/route_guard.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/homes/application/home_context_notifier.dart';
import 'package:gi_home/src/features/homes/domain/home_context.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Opens device [deviceId] of home [homeId], switching to that home first.
/// Waits for the homes to be read (a cold start from a notification), and
/// goes on even if the caller is replaced meanwhile by the home selection.
/// A home that cannot be reached leads to the notification list instead.
Future<void> openDeviceInHome(
  BuildContext context, {
  required String? homeId,
  required String deviceId,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final router = GoRouter.of(context);
  if (homeId != null) {
    final userId = container.read(currentUserProvider)?.id;
    await _homesAnswered(container);
    if (container.read(currentUserProvider)?.id != userId) return;
    switch (container.read(homeContextProvider)) {
      case HomesActive(:final home) when home.id == homeId:
        break;
      case HomesActive(:final homes) || HomesNeedSelection(:final homes)
          when homes.any((h) => h.id == homeId):
        await container.read(homeContextProvider.notifier).select(homeId);
      case HomesActive() || HomesNeedSelection() || HomesNone():
        router.go(AppRoutes.notifications);
        return;
      case HomesUnavailable(:final rememberedHomeId)
          when rememberedHomeId != homeId:
        router.go(AppRoutes.notifications);
        return;
      case HomesUnavailable() || HomesUnsupported() || HomesLoading():
        break;
    }
  }
  router.go(AppRoutes.device(deviceId));
}

/// Completes once the homes are known or known to be unreadable. The read
/// itself goes on after that (cache clean-up), which nothing here waits for.
Future<void> _homesAnswered(ProviderContainer container) async {
  if (container.read(homeContextProvider) is! HomesLoading) return;
  final answered = Completer<void>();
  final subscription = container.listen(homeContextProvider, (_, next) {
    if (next is! HomesLoading && !answered.isCompleted) answered.complete();
  });
  unawaited(container.read(homeContextProvider.notifier).refresh());
  await answered.future;
  subscription.close();
}
