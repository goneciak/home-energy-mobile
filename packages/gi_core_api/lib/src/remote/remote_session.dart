import 'dart:async';

import 'package:gi_core_api/src/auth/monotonic_clock.dart';
import 'package:gi_core_api/src/remote/cloud_models.dart';
import 'package:gi_core_api/src/remote/gi_cloud_client.dart';

/// Where the cloud token of one remote appliance is kept (secure storage in
/// the app).
abstract interface class CloudTokenStore {
  /// `null` when there is none. Throws when it cannot be read.
  Future<CloudToken?> read();

  Future<void> write(CloudToken token);

  Future<void> clear();
}

/// Keeps the token in memory, e.g. while an appliance is being added.
final class InMemoryCloudTokenStore implements CloudTokenStore {
  new([this.token]);

  CloudToken? token;

  @override
  Future<CloudToken?> read() async => token;

  @override
  Future<void> write(CloudToken value) async => token = value;

  @override
  Future<void> clear() async => token = null;
}

/// What is known about reaching the appliance remotely.
enum RemoteAccessState {
  /// Nothing stands in the way as far as is known.
  ready,

  /// The user has to sign in to GI Cloud again.
  signInRequired,

  /// The cloud account has no access to this appliance.
  accessDenied,

  /// GI Cloud answers, the appliance does not.
  applianceOffline,
}

/// The remote access to one appliance, shared by everything that talks to it:
/// the cloud token (in [CloudTokenStore]) and the `gi_remote` cookie, which
/// lives in memory only.
///
/// The cookie lasts 30 minutes and cannot be extended, so a new one is
/// obtained when it is older than [renewAfter] by the monotonic or the wall
/// clock; callers share one attempt. Nothing happens on a timer: only a
/// request that needs the cookie obtains one.
final class RemoteAccessSession {
  /// [origin] pins the appliance's remote address; without it the first one
  /// GI Cloud names is pinned.
  new({
    required this.cloud,
    required this.applianceId,
    required this._store,
    this._origin,
    MonotonicClock? clock,
    DateTime Function()? now,
  }) : _clock = clock ?? StopwatchClock(),
       _now = now ?? DateTime.now;

  static const renewAfter = Duration(minutes: 25);

  final GiCloudClient cloud;
  final String applianceId;
  final CloudTokenStore _store;
  final MonotonicClock _clock;
  final DateTime Function() _now;
  final _states = StreamController<RemoteAccessState>.broadcast();
  RemoteAccessState _state = RemoteAccessState.ready;
  Uri? _origin;
  _Cookie? _cookie;
  Future<String>? _inFlight;

  /// Bumped by [signIn] and [signOut]: an attempt started before them no
  /// longer counts.
  int _generation = 0;

  RemoteAccessState get state => _state;

  /// Changes of [state].
  Stream<RemoteAccessState> get states => _states.stream;

  /// The appliance's remote address; `null` before the first cookie of a
  /// session created without one.
  Uri? get origin => _origin;

  /// The `gi_remote` value for the next request. Throws [CloudFailure].
  Future<String> ensureSession() {
    final cookie = _cookie;
    if (cookie != null && _isFresh(cookie)) return Future.value(cookie.value);
    return _inFlight ??= _obtain().whenComplete(() => _inFlight = null);
  }

  /// Forgets [cookie] after the gateway refused it; a newer one is kept.
  void invalidate(String cookie) {
    if (_cookie?.value == cookie) _cookie = null;
  }

  /// Records what a request through the gateway showed. A required sign-in
  /// only ends with [signIn].
  void report(RemoteAccessState state) {
    if (_state != RemoteAccessState.signInRequired) _set(state);
  }

  /// Looks at the stored token without sending anything, so an expired
  /// sign-in is known right at the start. An unreadable store says nothing.
  Future<void> checkSignIn() async {
    final CloudToken? token;
    try {
      token = await _store.read();
    } on Object {
      return;
    }
    if (token == null || token.isExpiredAt(_now())) await _requireSignIn();
  }

  /// Takes over a fresh sign-in.
  Future<void> signIn(CloudToken token) async {
    await _store.write(token);
    _generation++;
    _cookie = null;
    _inFlight = null;
    _set(RemoteAccessState.ready);
  }

  /// Forgets the token and the cookie.
  Future<void> signOut() => _requireSignIn();

  Future<String> _obtain() async {
    final generation = _generation;
    final CloudToken? token;
    try {
      token = await _store.read();
    } on Object {
      throw const CloudFailure(CloudFailureKind.unreachable);
    }
    if (token == null || token.isExpiredAt(_now())) {
      await _requireSignIn();
      throw const CloudFailure(CloudFailureKind.signInRequired);
    }
    // Both ages start before the request: never younger than it really is.
    final obtainedAt = _clock.elapsed;
    final obtainedAtWall = _now();
    try {
      final url = await cloud.remoteSession(token, applianceId);
      final origin = Uri(scheme: url.scheme, host: url.host);
      if (_origin != null && _origin!.host != origin.host) {
        throw const CloudFailure(CloudFailureKind.unexpected);
      }
      final value = await cloud.exchange(url);
      if (generation != _generation) {
        throw const CloudFailure(CloudFailureKind.unreachable);
      }
      _origin ??= origin;
      _cookie = _Cookie(
        value,
        tokenExpiresAt: token.expiresAt,
        obtainedAt: obtainedAt,
        obtainedAtWall: obtainedAtWall,
      );
      _set(RemoteAccessState.ready);
      return value;
    } on CloudFailure catch (failure) {
      if (generation == _generation) {
        switch (failure.kind) {
          case CloudFailureKind.signInRequired:
            await _requireSignIn();
          case CloudFailureKind.notAuthorized:
            _set(RemoteAccessState.accessDenied);
          case _:
            break;
        }
      }
      rethrow;
    }
  }

  bool _isFresh(_Cookie cookie) {
    final wall = _now();
    return wall.isBefore(cookie.tokenExpiresAt) &&
        _clock.elapsed - cookie.obtainedAt < renewAfter &&
        wall.difference(cookie.obtainedAtWall) < renewAfter;
  }

  Future<void> _requireSignIn() async {
    _generation++;
    _cookie = null;
    _set(RemoteAccessState.signInRequired);
    try {
      await _store.clear();
    } on Object {
      // An expired or refused token is useless anyway.
    }
  }

  void _set(RemoteAccessState next) {
    if (next == _state) return;
    _state = next;
    if (!_states.isClosed) _states.add(next);
  }

  Future<void> dispose() => _states.close();
}

final class _Cookie {
  new(
    this.value, {
    required this.tokenExpiresAt,
    required this.obtainedAt,
    required this.obtainedAtWall,
  });

  final String value;
  final DateTime tokenExpiresAt;
  final Duration obtainedAt;
  final DateTime obtainedAtWall;
}
