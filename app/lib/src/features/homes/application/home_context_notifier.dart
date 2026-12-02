import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/lifecycle/app_foreground.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/core/polling/foreground_poller.dart';
import 'package:gi_home/src/features/appliance/application/appliance_profile_notifier.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/devices/application/device_snapshot.dart';
import 'package:gi_home/src/features/homes/application/home_access_doubts.dart';
import 'package:gi_home/src/features/homes/application/home_store_provider.dart';
import 'package:gi_home/src/features/homes/data/home_store.dart';
import 'package:gi_home/src/features/homes/domain/home_context.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'home_context_notifier.g.dart';

/// What the requests of one session are made with.
typedef _Session = ({
  GiCoreClient client,
  HomeStore store,
  String profileId,
  String userId,
});

/// The waits between the reads of the homes while they are unavailable.
@Riverpod(keepAlive: true)
List<Duration> homesRetryBackoff(Ref ref) => ForegroundPoller.defaultBackoff;

/// The homes of the signed-in user on the connected GI Core.
///
/// `GET /homes` is read after login and restore, on every return to the
/// foreground, on pull-to-refresh ([refresh]) and when a refusal puts the
/// access in doubt. One request runs at a time. The same refusal asks again
/// at most once per [doubtCooldown], so a poller that keeps being refused
/// never turns into a loop. A new answer applies at once; a failed one keeps
/// the last confirmed homes, unless the access was in doubt. While there are
/// none to keep ([HomesUnavailable]), or an older GI Core is only remembered
/// ([HomesUnsupported] not yet answered in this session), it asks again on its
/// own in the foreground, waiting as [homesRetryBackoffProvider] says.
@Riverpod(keepAlive: true)
class HomeContextNotifier extends _$HomeContextNotifier {
  static const doubtCooldown = Duration(seconds: 30);

  _Session? _session;
  Future<void>? _inFlight;
  bool _again = false;
  bool _doubted = false;
  final _lastDoubt = <String, DateTime>{};
  DateTime? _lastCheck;
  Timer? _retry;
  int _retries = 0;

  /// This session got a verdict from GI Core, not only a remembered one.
  bool _answered = false;
  ApiFailure? _lastFailure;

  @override
  HomeContext build() {
    _session = null;
    _inFlight = null;
    _again = false;
    _doubted = false;
    _lastDoubt.clear();
    _lastCheck = null;
    _retry = null;
    _retries = 0;
    _answered = false;
    _lastFailure = null;
    ref.onDispose(() => _retry?.cancel());
    final userId = ref.watch(currentUserProvider.select((user) => user?.id));
    if (userId == null) return const HomeContext.loading();
    final client = ref.watch(giCoreClientProvider);
    final profileId = ref.watch(
      applianceProfileProvider.select((profile) => profile?.profileId),
    );
    if (client == null || profileId == null) return const HomeContext.loading();
    final store = ref.watch(homeStoreProvider);
    final session = _session = (
      client: client,
      store: store,
      profileId: profileId,
      userId: userId,
    );

    final changes = client.homeAccessChanges.listen(
      (change) => _doubt('${change.code}/${change.homeId}'),
    );
    ref
      ..onDispose(changes.cancel)
      ..listen(homeAccessDoubtsProvider, (_, next) {
        if (next != null) _doubt(next.code);
      });
    final foreground = ref.watch(appForegroundProvider);
    var wasForeground = foreground.value;
    void onForeground() {
      final resumed = foreground.value && !wasForeground;
      wasForeground = foreground.value;
      if (!foreground.value) _retry?.cancel();
      if (resumed) unawaited(refresh());
    }

    foreground.addListener(onForeground);
    ref.onDispose(() => foreground.removeListener(onForeground));

    scheduleMicrotask(() {
      if (identical(_session, session)) unawaited(refresh());
    });
    final remembered = store.read(profileId: profileId, userId: userId);
    return remembered.support == HomeSupport.unsupported
        ? const HomeContext.unsupported()
        : const HomeContext.loading();
  }

  /// Completes when no read of the homes is running.
  @visibleForTesting
  Future<void> get idle => _inFlight ?? Future.value();

  /// Reads the homes again; joins a request already running. Never throws.
  Future<void> refresh() {
    final session = _session;
    if (session == null) return Future.value();
    return _inFlight ??= _run(session);
  }

  /// Reads the homes after a change made by the app: a request already
  /// running may predate it, so one more follows it.
  Future<void> refreshAfterWrite() {
    if (_inFlight != null) _again = true;
    return refresh();
  }

  /// An answer hints that the access may have changed without a refusal (the
  /// list of a home came back empty): reads the homes again, at most once per
  /// [doubtCooldown]. A failed read keeps the confirmed homes.
  void verifyAccess() {
    if (state is HomesUnsupported) return;
    final now = ref.read(clockProvider)();
    final last = _lastCheck;
    if (last != null && now.difference(last) < doubtCooldown) return;
    _lastCheck = now;
    unawaited(refresh());
  }

  /// Selects one of the listed homes and remembers it.
  Future<void> select(String homeId) async {
    final session = _session;
    final homes = switch (state) {
      HomesActive(:final homes) || HomesNeedSelection(:final homes) => homes,
      _ => const <HomeSummary>[],
    };
    final home = homes.where((home) => home.id == homeId).firstOrNull;
    if (session == null || home == null) return;
    state = HomeContext.active(home, homes);
    session.client.clearResponseCache();
    await session.store.remember(
      profileId: session.profileId,
      userId: session.userId,
      value: (homeId: home.id, support: HomeSupport.supported),
    );
  }

  void _doubt(String key) {
    // Without homes a refusal cannot be about one.
    if (state is HomesUnsupported) return;
    final now = ref.read(clockProvider)();
    final last = _lastDoubt[key];
    if (last != null && now.difference(last) < doubtCooldown) return;
    _lastDoubt[key] = now;
    _doubted = true;
    // The running request may predate the change: ask once more after it.
    if (_inFlight != null) _again = true;
    unawaited(refresh());
  }

  /// Answers of an earlier session or appliance are dropped.
  bool _isCurrent(_Session session) =>
      ref.mounted && identical(_session, session);

  Future<void> _run(_Session session) async {
    // Starts after the caller has stored the future that [refresh] joins.
    await null;
    _retry?.cancel();
    try {
      do {
        if (!_isCurrent(session)) return;
        _again = false;
        await _load(session);
      } while (_isCurrent(session) && _again);
    } finally {
      if (_isCurrent(session)) {
        _inFlight = null;
        _scheduleRetry();
      }
    }
  }

  /// Nothing else asks again while the homes are unavailable, or while an
  /// older GI Core is only remembered (it may have been upgraded): the other
  /// reads go on and look healthy.
  void _scheduleRetry() {
    final unconfirmed = switch (state) {
      HomesUnavailable() => true,
      HomesUnsupported() => !_answered,
      _ => false,
    };
    if (!unconfirmed) {
      _retries = 0;
      return;
    }
    if (!ref.read(appForegroundProvider).value) return;
    final backoff = ref.read(homesRetryBackoffProvider);
    var delay = backoff[min(_retries++, backoff.length - 1)];
    if (_lastFailure case RateLimitedFailure(:final retryAfter?)
        when retryAfter > delay) {
      delay = retryAfter;
    }
    _retry = Timer(delay, () => unawaited(refresh()));
  }

  Future<void> _load(_Session session) async {
    final (:client, :store, :profileId, :userId) = session;
    final HomeDiscovery found;
    try {
      found = await client.discoverHomes();
    } on Object {
      _lastFailure = null;
      if (_isCurrent(session)) await _failed(session, null);
      return;
    }
    if (!_isCurrent(session)) return;
    _lastFailure = found.failure;
    if (found.support != HomeSupport.unknown) _answered = true;
    switch (found.support) {
      case HomeSupport.unknown:
        await _failed(session, found.failure);
      case HomeSupport.unsupported:
        // A doubt raised during the request waits for the one after it.
        if (!_again) _doubted = false;
        state = const HomeContext.unsupported();
        await store.remember(
          profileId: profileId,
          userId: userId,
          value: (homeId: null, support: HomeSupport.unsupported),
        );
        await store.wipeCache(profileId);
      case HomeSupport.supported:
        if (!_again) _doubted = false;
        final homes = found.homes;
        final remembered = store.read(profileId: profileId, userId: userId);
        final before = state.activeHome?.id;
        final chosen =
            homes.where((h) => h.id == remembered.homeId).firstOrNull ??
            (homes.length == 1 ? homes.single : null);
        state = chosen != null
            ? HomeContext.active(chosen, homes)
            : homes.isEmpty
            ? const HomeContext.noHome()
            : HomeContext.needsSelection(homes);
        if (before != null && before != chosen?.id) {
          session.client.clearResponseCache();
        }
        // Before any other await: a [select] made meanwhile is stored last.
        await store.remember(
          profileId: profileId,
          userId: userId,
          value: (homeId: chosen?.id, support: HomeSupport.supported),
        );
        if (!_isCurrent(session)) return;
        // What was cached for a home that is gone, or for none, goes.
        await _purge(session, {for (final home in homes) home.id});
        if (!_isCurrent(session)) return;
        await store.writeHomes(
          profileId: profileId,
          userId: userId,
          homes: homes,
        );
    }
  }

  Future<void> _purge(_Session session, Set<String> homes) async {
    try {
      await ref
          .read(deviceSnapshotKeeperProvider)
          .retainHomes(
            profileId: session.profileId,
            userId: session.userId,
            homes: homes,
          );
    } on Object {
      // Never shown for another home: the keys name the home.
    }
  }

  Future<void> _failed(_Session session, ApiFailure? failure) async {
    final confirmed = switch (state) {
      HomesActive() || HomesNeedSelection() || HomesNone() => true,
      _ => false,
    };
    if (state is HomesUnsupported || (confirmed && !_doubted)) return;
    final (:client, :store, :profileId, :userId) = session;
    final remembered = store.read(profileId: profileId, userId: userId);
    final cached = await store.readHomes(profileId: profileId, userId: userId);
    if (!_isCurrent(session)) return;
    state = HomeContext.unavailable(
      knownSupport:
          remembered.support == HomeSupport.supported ||
              client.homeSupport == HomeSupport.supported
          ? HomeSupport.supported
          : HomeSupport.unknown,
      rememberedHomeId: remembered.homeId,
      cachedHomes: cached,
      failure: failure,
    );
  }
}
