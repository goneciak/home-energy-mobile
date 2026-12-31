import 'dart:async';

import 'package:gi_home/src/core/polling/polling_providers.dart';
import 'package:gi_home/src/features/appliance/application/appliance_profile_notifier.dart';
import 'package:gi_home/src/features/appliance/application/connection_router.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/remote/application/remote_connect_controller.dart';
import 'package:gi_home/src/features/remote/application/remote_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'cloud_sign_in_controller.g.dart';

/// Signing in to GI Cloud again for the instance in use. The GI Home session
/// stays as it is.
@riverpod
class CloudSignInController extends _$CloudSignInController {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<bool> submit({required String email, required String password}) async {
    final link = ref.read(applianceProfileProvider)?.remote;
    final session = ref.read(activeRemoteSessionProvider);
    if (link == null || session == null || state.isLoading) return false;
    final sessions = ref.read(remoteSessionsProvider);
    final container = ref.container;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      final cloud = sessions.cloud(Uri.parse(link.cloudOrigin));
      try {
        final token = await cloud.login(
          email: email.trim(),
          password: password,
        );
        // Another account would only lead to a refusal later.
        final appliances = await cloud.appliances(token);
        if (!appliances.any((a) => a.applianceId == link.applianceId)) {
          throw const RemoteConnectException(RemoteProblem.accessDenied);
        }
        await session.signIn(token);
      } finally {
        cloud.close();
      }
    });
    if (ref.mounted) state = result;
    if (result.hasError) return false;
    // The router leaves this screen; what failed meanwhile runs again.
    container.read(connectionRouterProvider)?.invalidate();
    if (container.read(authSessionProvider).hasError) {
      container.read(authSessionProvider.notifier).retryRestore();
    }
    container.read(applianceReachabilityProvider).reset();
    unawaited(container.read(pollCoordinatorProvider).refreshAll());
    return true;
  }
}
