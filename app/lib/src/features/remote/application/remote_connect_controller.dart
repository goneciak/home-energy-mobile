import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/l10n/request_language.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/appliance/application/instance_connection_manager.dart';
import 'package:gi_home/src/features/appliance/domain/instance_parts.dart';
import 'package:gi_home/src/features/diagnostics/application/diagnostics_providers.dart';
import 'package:gi_home/src/features/remote/application/remote_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'remote_connect_controller.g.dart';

/// What stands in the way of a remote connection, beyond a [CloudFailure].
enum RemoteProblem {
  /// The account has no active appliance.
  noAppliances,

  /// GI Cloud answers, the appliance does not.
  offline,

  /// The account has no access to the appliance.
  accessDenied,

  /// The appliance is not set up yet; that happens at home.
  notSetUp,
}

final class RemoteConnectException implements Exception {
  const new(this.problem);

  final RemoteProblem problem;

  @override
  String toString() => 'RemoteConnectException(${problem.name})';
}

/// The appliance reached remotely, waiting for "yes, connect".
@immutable
final class RemoteCandidate {
  const new({required this.probe, required this.link, required this.token});

  final ProbeResult probe;
  final RemoteLink link;
  final CloudToken token;
}

@immutable
final class RemoteConnectState {
  const new({
    this.busy = false,
    this.error,
    this.choices = const [],
    this.candidate,
  });

  final bool busy;
  final Object? error;

  /// Several appliances to pick from.
  final List<CloudAppliance> choices;
  final RemoteCandidate? candidate;
}

/// "Connect remotely (GI Cloud)": cloud sign-in, choice of the appliance,
/// the same probe and confirmation as in the home network. The password goes
/// to GI Cloud once and is kept nowhere; nothing is saved before
/// [confirm].
@riverpod
class RemoteConnectController extends _$RemoteConnectController {
  GiCloudClient? _cloud;
  late CloudToken _token;

  @override
  RemoteConnectState build() {
    ref.onDispose(() => _cloud?.close());
    return const RemoteConnectState();
  }

  Future<void> signIn({
    required String address,
    required String email,
    required String password,
  }) => _run(() async {
    final origin = parseCloudOrigin(address);
    _cloud?.close();
    final cloud = _cloud = ref.read(remoteSessionsProvider).cloud(origin);
    final token = _token = await cloud.login(
      email: email.trim(),
      password: password,
    );
    if (!ref.mounted) return const RemoteConnectState();
    try {
      await ref.read(consoleAddressStoreProvider).write('$origin');
    } on Object {
      // Only the pre-filled field.
    }
    final appliances = await cloud.appliances(token);
    if (appliances.isEmpty) {
      throw const RemoteConnectException(RemoteProblem.noAppliances);
    }
    return appliances.length == 1
        ? await _open(appliances.single.applianceId)
        : RemoteConnectState(choices: appliances);
  });

  Future<void> choose(String applianceId) =>
      _run(() => _open(applianceId), choices: state.choices);

  /// Back to the sign-in form.
  void reset() => state = const RemoteConnectState();

  /// Saves the appliance and puts it in use. Returns `false` when that
  /// cannot be done now.
  Future<bool> confirm() async {
    final candidate = state.candidate;
    if (candidate == null || state.busy) return false;
    state = RemoteConnectState(busy: true, candidate: candidate);
    try {
      final connected = await ref
          .read(instanceConnectionManagerProvider)
          .connectRemote(
            candidate.probe,
            candidate.link,
            candidate.token,
            // The confirmation shows it.
            cleartextNoticeShown: true,
          );
      if (!connected && ref.mounted) state = const RemoteConnectState();
      return connected;
    } on Object catch (error) {
      if (ref.mounted) {
        state = RemoteConnectState(error: error, candidate: candidate);
      }
      return false;
    }
  }

  Future<RemoteConnectState> _open(String applianceId) async {
    final cloud = _cloud!;
    final token = _token;
    final sessions = ref.read(remoteSessionsProvider);
    final session = RemoteAccessSession(
      cloud: cloud,
      applianceId: applianceId,
      store: InMemoryCloudTokenStore(token),
      now: ref.read(clockProvider),
    );
    final probe = ApplianceProbe(
      clientInfo: ref.read(clientInfoProvider),
      acceptLanguage: ref.read(requestLanguageProvider).call,
      httpClientAdapter: sessions.adapter(session),
      onFailure: ref.read(diagnosticsServiceProvider).recordFailure,
    );
    final ProbeResult result;
    try {
      await session.ensureSession();
      result = await probe.probeAddress(
        ApplianceAddress.parse('${session.origin}'),
      );
    } on Object {
      switch (session.state) {
        case RemoteAccessState.applianceOffline:
          throw const RemoteConnectException(RemoteProblem.offline);
        case RemoteAccessState.accessDenied:
          throw const RemoteConnectException(RemoteProblem.accessDenied);
        case _:
          rethrow;
      }
    } finally {
      unawaited(session.dispose());
    }
    if (!result.setup.initialized) {
      throw const RemoteConnectException(RemoteProblem.notSetUp);
    }
    return RemoteConnectState(
      candidate: RemoteCandidate(
        probe: result,
        link: RemoteLink(
          cloudOrigin: '${cloud.origin}',
          applianceId: applianceId,
        ),
        token: token,
      ),
    );
  }

  Future<void> _run(
    Future<RemoteConnectState> Function() step, {
    List<CloudAppliance> choices = const [],
  }) async {
    if (state.busy) return;
    state = RemoteConnectState(busy: true, choices: choices);
    RemoteConnectState next;
    try {
      next = await step();
    } on Object catch (error) {
      next = RemoteConnectState(error: error, choices: choices);
    }
    if (ref.mounted) state = next;
  }
}
