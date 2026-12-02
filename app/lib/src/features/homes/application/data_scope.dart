import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/data/scope_key.dart';
import 'package:gi_home/src/features/appliance/application/appliance_profile_notifier.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/homes/application/home_context_notifier.dart';
import 'package:gi_home/src/features/homes/application/home_store_provider.dart';
import 'package:gi_home/src/features/homes/domain/home_context.dart';
import 'package:meta/meta.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'data_scope.g.dart';

/// Which data the app shows now and whether it may ask GI Core for it.
@immutable
final class DataScope {
  const new({this.key, this.ready = true, this.homeId, this.failure});

  /// Whose data may be shown, including what was cached; `null` when none is
  /// kept or may be shown.
  final ScopeKey? key;

  /// Whether reads that depend on the home may be sent. While `false` the
  /// screens show that they are loading (or [failure]), never the data of
  /// another home.
  final bool ready;

  /// The `homeId` of those reads; `null` on a GI Core without homes.
  final String? homeId;

  /// GI Core has homes and they could not be read: why.
  final ApiFailure? failure;

  @override
  bool operator ==(Object other) =>
      other is DataScope &&
      other.key == key &&
      other.ready == ready &&
      other.homeId == homeId &&
      other.failure == failure;

  @override
  int get hashCode => Object.hash(key, ready, homeId, failure);

  @override
  String toString() => 'DataScope($key, ready: $ready, failure: $failure)';
}

/// The [DataScope] of the session. Every provider of home-dependent data
/// watches it, so a change of home rebuilds them.
@Riverpod(keepAlive: true)
DataScope dataScope(Ref ref) {
  // Each part is optional: without a session (or for a screen hosted on its
  // own) there is nothing to scope by.
  T? tryWatch<T>(T Function() read) {
    try {
      return read();
    } on Object {
      return null;
    }
  }

  final userId = tryWatch(
    () => ref.watch(currentUserProvider.select((user) => user?.id)),
  );
  final profileId = tryWatch(
    () => ref.watch(
      applianceProfileProvider.select((profile) => profile?.profileId),
    ),
  );
  final homes = tryWatch(() => ref.watch(homeContextProvider));
  ScopeKey? keyOf(String? home) => userId == null || profileId == null
      ? null
      : ScopeKey(instance: profileId, user: userId, home: home);

  switch (homes) {
    case null:
      return const DataScope();
    case HomesUnsupported():
      return DataScope(key: keyOf(null));
    case HomesActive(:final home):
      return DataScope(key: keyOf(home.id), homeId: home.id);
    case HomesNone() || HomesNeedSelection():
      return const DataScope(ready: false);
    case HomesLoading():
      // Without a client there is no GI Core that could be asked.
      if (tryWatch(() => ref.watch(giCoreClientProvider)) == null) {
        return const DataScope();
      }
      // Signed out: nothing may be asked.
      if (userId == null) return const DataScope(ready: false);
      // Without a saved profile the homes are never read.
      if (profileId == null) return const DataScope();
      final remembered = tryWatch(
        () => ref
            .watch(homeStoreProvider)
            .read(profileId: profileId, userId: userId),
      );
      final home = remembered?.homeId;
      final needsHome =
          remembered?.support == HomeSupport.supported && home == null;
      return DataScope(key: needsHome ? null : keyOf(home), ready: false);
    case HomesUnavailable(
      :final knownSupport,
      :final rememberedHomeId,
      :final failure,
    ):
      // Never proven to have homes: ask as an older GI Core is asked.
      if (knownSupport != HomeSupport.supported) {
        return DataScope(key: keyOf(null));
      }
      return DataScope(
        key: rememberedHomeId == null ? null : keyOf(rememberedHomeId),
        ready: false,
        failure:
            failure ?? const ApiFailure.unexpectedResponse(statusCode: 200),
      );
  }
}

/// A token for reads that outlive their provider's listeners (a `Future`
/// somebody awaits): cancelled only when the home is changed.
@Riverpod(keepAlive: true)
CancelToken scopeCancel(Ref ref) {
  ref.watch(dataScopeProvider.select((scope) => scope.key));
  final token = CancelToken();
  ref.onDispose(token.cancel);
  return token;
}

extension DataScopeReads on Ref {
  /// For a `Future` provider of home-dependent data: `null` when it may read
  /// now; otherwise what it returns instead, which stays loading until the
  /// home is known, or fails with the reason the homes could not be read.
  Future<T>? holdForScope<T>() {
    final held = watch(
      dataScopeProvider.select(
        (scope) => (ready: scope.ready, failure: scope.failure),
      ),
    );
    if (held.ready) return null;
    final failure = held.failure;
    return failure == null ? Completer<T>().future : Future<T>.error(failure);
  }

  /// A token cancelling the reads of this provider once it is rebuilt (the
  /// home or the client changed) or disposed. Never for writes.
  CancelToken cancelOnDispose() {
    final token = CancelToken();
    onDispose(token.cancel);
    return token;
  }
}
