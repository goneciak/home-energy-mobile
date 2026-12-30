import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/l10n/request_language.dart';
import 'package:gi_home/src/core/lifecycle/app_foreground.dart';
import 'package:gi_home/src/core/platform/network_change_source.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/core/polling/polling_providers.dart';
import 'package:gi_home/src/features/appliance/application/appliance_profile_notifier.dart';
import 'package:gi_home/src/features/appliance/application/appliance_rebinder.dart';
import 'package:gi_home/src/features/appliance/domain/appliance_profile.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/remote/application/remote_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'connection_router.g.dart';

/// Where a routed instance is reached right now.
sealed class RouteState {
  const new();
}

/// Not known yet, or being looked at again.
final class RouteChecking extends RouteState {
  const new();
}

/// Directly, in the home network.
final class RouteHome extends RouteState {
  const new(this.route, this.verifiedAt);

  final CoreRoute route;
  final DateTime verifiedAt;
}

/// Through GI Cloud.
final class RouteRelay extends RouteState {
  const new(this.route);

  final CoreRoute route;
}

/// Neither way answers.
final class RouteNone extends RouteState {
  const new(this.failure, this.at);

  final ApiFailure failure;
  final DateTime at;
}

/// Chooses the way to an instance that has both: the home network first,
/// GI Cloud only when that fails, and the home network again as soon as it
/// answers.
///
/// A route is handed out only after `/health/live` and `/setup/status` on it
/// showed the saved fingerprint, the same check the connection ladder uses.
/// Those requests carry no credentials. Nothing here sends a write.
final class ConnectionRouter extends ChangeNotifier implements RouteResolver {
  new({
    required this.profile,
    required this.probeHome,
    required this.probeRelay,
    required this.network,
    required this.foreground,
    DateTime Function()? now,
    this.onUsable,
    this.onHomeUnreachable,
  }) : _now = now ?? DateTime.now {
    _wasForeground = foreground.value;
    foreground.addListener(_onForegroundChanged);
  }

  /// How long a verified home address is used without another look.
  static const homeTtl = Duration(seconds: 60);

  /// How long "neither answers" is repeated without another try.
  static const failureHold = Duration(seconds: 5);

  /// How long the home address may take to answer.
  static const homeHealthTimeout = Duration(milliseconds: 1500);
  static const homeDeadline = Duration(seconds: 4);

  /// How often the home network is tried while on GI Cloud.
  static const returnEvery = Duration(seconds: 60);

  /// How often a new home address is searched for at most.
  static const searchEvery = Duration(seconds: 60);

  /// The saved instance, as it is now.
  final ApplianceProfile Function() profile;
  final Future<ProbeResult> Function(ApplianceAddress address) probeHome;
  final Future<ProbeResult> Function(ApplianceAddress address) probeRelay;
  final Future<NetworkState?> Function() network;
  final ValueListenable<bool> foreground;
  final DateTime Function() _now;

  /// A route works again after none did, or the way changed.
  final void Function()? onUsable;

  /// The home address did not answer on a network that could be the home one.
  final void Function()? onHomeUnreachable;

  RouteState _state = const RouteChecking();

  /// The latest outcome of a selection, kept while the next one runs.
  RouteState? _settled;
  int _generation = 0;
  Future<CoreRoute>? _inFlight;
  Timer? _return;
  DateTime? _lastSearch;
  late bool _wasForeground;
  bool _disposed = false;

  RouteState get state => _state;

  /// Bumped by [invalidate].
  int get generation => _generation;

  @override
  Future<CoreRoute> resolve() {
    switch (_state) {
      case RouteHome(:final route, :final verifiedAt)
          when _now().difference(verifiedAt) < homeTtl &&
              '${route.address}' == profile().baseUrl:
        return Future.value(route);
      case RouteRelay(:final route):
        return Future.value(route);
      case RouteNone(:final failure, :final at)
          when _now().difference(at) < failureHold:
        return Future.error(failure);
      case _:
        return _inFlight ??= _select().whenComplete(() => _inFlight = null);
    }
  }

  /// Selects now, without a request waiting for it.
  Future<void> reselect() async {
    if (_disposed) return;
    try {
      await resolve();
    } on Object {
      // Kept in [state].
    }
  }

  /// Forgets what is known; the next request looks again, home first.
  void invalidate() {
    if (_disposed) return;
    _generation++;
    _inFlight = null;
    _return?.cancel();
    _set(const RouteChecking());
  }

  @override
  void reportFailure(CoreRoute route) {
    if (route.generation == _generation) invalidate();
  }

  Future<CoreRoute> _select() async {
    final generation = _generation;
    final saved = profile();
    final mobileOnly = await _mobileOnly();
    var home = false;
    if (!mobileOnly) home = await _homeAnswers(saved);
    // Looked at again since: that selection counts.
    if (_stale(generation)) return await resolve();
    if (home) return _use(_homeRoute(saved, generation));
    if (!mobileOnly) _searchHome();

    ApiFailure failure;
    try {
      final address = ApplianceAddress.parse(saved.remoteUrl!);
      final result = await probeRelay(address);
      if (_stale(generation)) return await resolve();
      if (saved.isSameAppliance(result.setup)) {
        return _use(
          CoreRoute(RouteKind.relay, address, generation: generation),
        );
      }
      // GI Cloud leads to this very appliance id, so its word counts.
      failure = result.setup.initialized
          ? const ApiFailure.differentAppliance()
          : const ApiFailure.applianceReset();
    } on ApiFailure catch (error) {
      failure = switch (error) {
        UnreachableFailure() || TlsUntrustedFailure() => error,
        // Nothing of the request itself was sent.
        _ => const ApiFailure.unreachable(
          reason: RemoteFailureReasons.unavailable,
        ),
      };
      // "Mobile data only" can still mean a Wi-Fi without internet, which
      // the system passes over: look there before giving up.
      if (mobileOnly && await _homeAnswers(saved)) {
        if (_stale(generation)) return await resolve();
        return _use(_homeRoute(saved, generation));
      }
    }
    if (_stale(generation)) return await resolve();
    _settled = RouteNone(failure, _now());
    _set(_settled!);
    throw failure;
  }

  bool _stale(int generation) => !_disposed && generation != _generation;

  CoreRoute _homeRoute(ApplianceProfile saved, int generation) =>
      CoreRoute(RouteKind.lan, saved.address, generation: generation);

  CoreRoute _use(CoreRoute route) {
    if (_disposed) return route;
    final previous = _settled;
    final next = route.kind == RouteKind.lan
        ? RouteHome(route, _now())
        : RouteRelay(route);
    _settled = next;
    _return?.cancel();
    if (next is RouteRelay) _return = Timer(returnEvery, _tryReturn);
    _set(next);
    if (previous != null && previous.runtimeType != next.runtimeType) {
      onUsable?.call();
    }
    return route;
  }

  Future<bool> _homeAnswers(ApplianceProfile saved) async {
    try {
      final result = await probeHome(saved.address).timeout(homeDeadline);
      // Another appliance, or one not set up, only means "not here".
      return saved.isSameAppliance(result.setup);
    } on Object {
      return false;
    }
  }

  Future<bool> _mobileOnly() async {
    final NetworkState? state;
    try {
      state = await network();
    } on Object {
      return false;
    }
    return state != null &&
        state.kinds.length == 1 &&
        state.kinds.single == NetworkKind.mobile;
  }

  void _searchHome() {
    final last = _lastSearch;
    final now = _now();
    if (last != null && now.difference(last) < searchEvery) return;
    _lastSearch = now;
    onHomeUnreachable?.call();
  }

  /// On GI Cloud: has the home network come back? Requests do not wait.
  Future<void> _tryReturn() async {
    final generation = _generation;
    if (_disposed || _state is! RouteRelay) return;
    final saved = profile();
    final home =
        foreground.value && !await _mobileOnly() && await _homeAnswers(saved);
    if (_disposed || generation != _generation || _state is! RouteRelay) return;
    if (home) {
      _use(_homeRoute(saved, generation));
    } else {
      _return?.cancel();
      _return = Timer(returnEvery, _tryReturn);
    }
  }

  void _onForegroundChanged() {
    final resumed = foreground.value && !_wasForeground;
    _wasForeground = foreground.value;
    if (!resumed) return;
    invalidate();
    unawaited(reselect());
  }

  void _set(RouteState next) {
    if (_disposed) return;
    _state = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _return?.cancel();
    foreground.removeListener(_onForegroundChanged);
    super.dispose();
  }
}

/// A router of the saved instance [saved] with the app's probes. Its probes
/// feed no diagnostics, so being away from home is not counted as a failure.
ConnectionRouter createConnectionRouter(
  Ref ref,
  ApplianceProfile Function() saved, {
  void Function()? onUsable,
  void Function()? onHomeUnreachable,
}) {
  final clientInfo = ref.read(clientInfoProvider);
  final language = ref.read(requestLanguageProvider);
  final lanAdapter = ref.read(coreHttpClientAdapterProvider);
  final sessions = ref.read(remoteSessionsProvider);
  return ConnectionRouter(
    profile: saved,
    probeHome: (address) => ApplianceProbe(
      clientInfo: clientInfo,
      acceptLanguage: language.call,
      httpClientAdapter: lanAdapter,
    ).probeAddress(address, healthTimeout: ConnectionRouter.homeHealthTimeout),
    probeRelay: (address) {
      final profile = saved();
      return ApplianceProbe(
        clientInfo: clientInfo,
        acceptLanguage: language.call,
        httpClientAdapter: sessions.adapter(
          sessions.of(profile.profileId, profile.remote!, profile.remoteUrl!),
        ),
      ).probeAddress(address);
    },
    network: ref.read(networkChangeSourceProvider).current,
    foreground: ref.read(appForegroundProvider),
    now: ref.read(clockProvider),
    onUsable: onUsable,
    onHomeUnreachable: onHomeUnreachable,
  );
}

/// The router of the instance in use; `null` unless it has both ways.
@Riverpod(keepAlive: true)
ConnectionRouter? connectionRouter(Ref ref) {
  final connection = ref.watch(
    applianceProfileProvider.select((p) => p?.connection),
  );
  if (connection == null || !connection.routed) return null;
  var saved = ref.read(applianceProfileProvider)!;
  // Providers that depend on this one are read outside of its own frame.
  final container = ref.container;
  final router = createConnectionRouter(
    ref,
    () => saved,
    onUsable: () => scheduleMicrotask(() {
      if (!ref.mounted) return;
      container.read(applianceReachabilityProvider).reset();
      unawaited(container.read(pollCoordinatorProvider).refreshAll());
      final auth = container.read(authSessionProvider);
      if (auth.hasError && !auth.isLoading) {
        container.read(authSessionProvider.notifier).retryRestore();
      }
    }),
    onHomeUnreachable: () => scheduleMicrotask(() {
      if (!ref.mounted) return;
      unawaited(
        container
            .read(applianceRebinderProvider)
            .rebindIfMoved()
            .then<void>((_) {}, onError: (Object _) {}),
      );
    }),
  );
  ref
    ..listen(applianceProfileProvider, (previous, next) {
      if (next == null || next.profileId != connection.profileId) return;
      final moved = next.baseUrl != saved.baseUrl;
      saved = next;
      if (moved) {
        router.invalidate();
        unawaited(router.reselect());
      }
    })
    ..onDispose(router.dispose);
  return router;
}

/// [ConnectionRouter.state] of the instance in use; `null` when it has one
/// way only.
@Riverpod(keepAlive: true)
class ActiveRoute extends _$ActiveRoute {
  @override
  RouteState? build() {
    final router = ref.watch(connectionRouterProvider);
    if (router == null) return null;
    void changed() => state = router.state;
    router.addListener(changed);
    ref.onDispose(() => router.removeListener(changed));
    return router.state;
  }
}

/// Changes whenever the event stream has to be opened again; `null` while it
/// cannot be used (GI Cloud does not carry it).
@Riverpod(keepAlive: true)
class HomeStreamKey extends _$HomeStreamKey {
  String? _last;

  @override
  String? build() {
    final (hasRemote, routed) = ref.watch(
      applianceProfileProvider.select(
        (p) => (p?.remote != null, p?.connection.routed ?? false),
      ),
    );
    if (!routed) return hasRemote ? null : 'home';
    return switch (ref.watch(activeRouteProvider)) {
      RouteHome(:final route) => _last = '${route.address}#${route.generation}',
      // Unchanged while it is being looked at.
      RouteChecking() => _last,
      _ => _last = null,
    };
  }
}
