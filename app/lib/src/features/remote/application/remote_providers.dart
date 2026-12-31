import 'dart:async';

import 'package:dio/dio.dart' show HttpClientAdapter;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/appliance/application/appliance_profile_notifier.dart';
import 'package:gi_home/src/features/appliance/domain/instance_parts.dart';
import 'package:gi_home/src/features/remote/data/console_address_store.dart';
import 'package:gi_home/src/features/remote/data/secure_cloud_token_store.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'remote_providers.g.dart';

/// Transport of the GI Cloud calls; `null` is the network. Overridden in
/// tests.
@Riverpod(keepAlive: true)
HttpClientAdapter? cloudHttpClientAdapter(Ref ref) => null;

/// The [RemoteAccessSession]s of the saved remote appliances, one each, so
/// the client, the probes and the screens share the cookie and the state.
final class RemoteSessions {
  new(this._ref);

  final Ref _ref;
  final _sessions = <String, (RemoteLink, String, RemoteAccessSession)>{};

  /// A client of the console at [origin].
  GiCloudClient cloud(Uri origin) => GiCloudClient(
    origin: origin,
    userAgent: _ref.read(clientInfoProvider).userAgent,
    httpClientAdapter: _ref.read(cloudHttpClientAdapterProvider),
  );

  CloudTokenStore store(String profileId) => SecureCloudTokenStore(
    storage: _ref.read(secureStorageProvider),
    profileId: profileId,
  );

  /// The session of the saved instance [profileId], reached through [link]
  /// at [baseUrl].
  RemoteAccessSession of(String profileId, RemoteLink link, String baseUrl) {
    final known = _sessions[profileId];
    if (known != null && known.$1 == link && known.$2 == baseUrl) {
      return known.$3;
    }
    final session = RemoteAccessSession(
      cloud: cloud(Uri.parse(link.cloudOrigin)),
      applianceId: link.applianceId,
      origin: Uri.parse(baseUrl),
      store: store(profileId),
      now: _ref.read(clockProvider),
    );
    _sessions[profileId] = (link, baseUrl, session);
    return session;
  }

  /// The transport of a GI Core client or probe of that instance. Each has
  /// its own, since closing one closes its connections.
  HttpClientAdapter adapter(RemoteAccessSession session) =>
      RemoteGatewayAdapter(
        session,
        inner: _ref.read(coreHttpClientAdapterProvider),
      );

  /// Takes over a fresh sign-in for [profileId]. A session in use for the
  /// same address stays, since its clients hold on to it; any other one is
  /// replaced.
  Future<void> signIn(
    String profileId,
    RemoteLink link,
    String baseUrl,
    CloudToken token,
  ) async {
    final known = _sessions[profileId];
    if (known != null && known.$1 == link && known.$2 == baseUrl) {
      await known.$3.signIn(token);
      return;
    }
    await forget(profileId);
    await store(profileId).write(token);
  }

  /// Signs [profileId] out of GI Cloud; the instance stays reachable remotely
  /// after the next sign-in.
  Future<void> signOut(String profileId) async {
    final known = _sessions[profileId];
    if (known != null) {
      await known.$3.signOut();
      return;
    }
    try {
      await store(profileId).clear();
    } on Object {
      // A token left behind expires within a day.
    }
  }

  /// Signs [profileId] out of GI Cloud and drops its session: it was removed
  /// or is reached in the home network again.
  Future<void> forget(String profileId) async {
    final known = _sessions.remove(profileId);
    known?.$3.cloud.close();
    try {
      await store(profileId).clear();
    } on Object {
      // A token left behind expires within a day and is never used again.
    }
  }
}

@Riverpod(keepAlive: true)
RemoteSessions remoteSessions(Ref ref) => RemoteSessions(ref);

@Riverpod(keepAlive: true)
ConsoleAddressStore consoleAddressStore(Ref ref) =>
    ConsoleAddressStore(ref.watch(sharedPreferencesProvider));

/// The remote session of the instance in use; `null` for one in the home
/// network.
@Riverpod(keepAlive: true)
RemoteAccessSession? activeRemoteSession(Ref ref) {
  final target = ref.watch(
    applianceProfileProvider.select((profile) {
      final link = profile?.remote;
      return link == null
          ? null
          : (profile!.profileId, link, profile.remoteUrl ?? profile.baseUrl);
    }),
  );
  if (target == null) return null;
  return ref.watch(remoteSessionsProvider).of(target.$1, target.$2, target.$3);
}

/// [RemoteAccessSession.state] of the instance in use; `null` for one in the
/// home network. An expired stored sign-in is noticed right away.
@Riverpod(keepAlive: true)
class ActiveRemoteState extends _$ActiveRemoteState {
  @override
  RemoteAccessState? build() {
    final session = ref.watch(activeRemoteSessionProvider);
    if (session == null) return null;
    final changes = session.states.listen((next) => state = next);
    ref.onDispose(changes.cancel);
    unawaited(session.checkSignIn());
    return session.state;
  }
}
