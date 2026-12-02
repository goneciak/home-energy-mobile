import 'package:gi_core_api/gi_core_api.dart';

/// Keeps the clients of one saved instance from getting in each other's way.
///
/// A client that is being replaced may still be rotating its refresh token.
/// The next client of the same instance reads the vault only after that
/// ended ([retire]), so a token is never sent twice. Once an instance is
/// removed, nothing writes to its vault any more.
final class InstanceVaults {
  final _retiring = <String, Future<void>>{};
  final _removed = <String>{};

  /// [settled] completes when the session work of a replaced client of
  /// [profileId] has ended.
  void retire(String profileId, Future<void> settled) {
    _retiring[profileId] = Future.wait<void>([?_retiring[profileId], settled])
        .then<void>((_) {}, onError: (Object _) {});
  }

  /// Drops every later write for [profileId], which is being removed.
  void remove(String profileId) => _removed.add(profileId);

  /// [inner] as one client of [profileId] sees it.
  TokenVault bind(String profileId, TokenVault inner) => _BoundVault(
    inner,
    after: _retiring[profileId],
    isRemoved: () => _removed.contains(profileId),
  );
}

final class _BoundVault implements TokenVault {
  new(this._inner, {required this.after, required this.isRemoved});

  final TokenVault _inner;
  final Future<void>? after;
  final bool Function() isRemoved;

  @override
  Future<VaultResult> read() async {
    if (after case final earlier?) await earlier;
    if (isRemoved()) return const VaultAbsent();
    return await _inner.read();
  }

  @override
  Future<void> write(RefreshCredential credential) async {
    if (!isRemoved()) await _inner.write(credential);
  }

  @override
  Future<void> clear() => _inner.clear();

  @override
  Future<PersistedAccessToken?> readAccessToken() async {
    if (after case final earlier?) await earlier;
    if (isRemoved()) return null;
    return await _inner.readAccessToken();
  }

  @override
  Future<void> writeAccessToken(PersistedAccessToken token) async {
    if (!isRemoved()) await _inner.writeAccessToken(token);
  }

  @override
  Future<void> clearAccessToken() => _inner.clearAccessToken();
}
