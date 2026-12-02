import 'package:meta/meta.dart';

/// Whose data something is: one saved instance (its profile id), one account
/// and, on a GI Core with homes, one home.
///
/// Every cache and storage key of per-user data is built here, so two
/// instances, accounts or homes can never share an entry. All secure-storage
/// keys stay under the profile prefix, which a reinstall wipes.
@immutable
final class ScopeKey {
  const new({required this.instance, required this.user, this.home});

  /// The profile id of the saved GI Core.
  final String instance;

  /// The signed-in account.
  final String user;

  /// The home, or `null` on a GI Core without homes.
  final String? home;

  /// Where the device list snapshot of this scope is kept.
  String get snapshotKey {
    final home = this.home;
    return '${snapshotsOfUser(instance, user)}/'
        '${home == null ? 'none' : 'home/$home'}';
  }

  /// The snapshot key of app versions that knew no homes: read as the scope
  /// without a home.
  String get legacySnapshotKey => snapshotsOfUser(instance, user);

  /// Prefix of every snapshot of [instance].
  static String snapshotsOf(String instance) => 'p/$instance/snap/';

  /// Common start of the snapshot keys of [user] on [instance].
  static String snapshotsOfUser(String instance, String user) =>
      '${snapshotsOf(instance)}$user';

  /// Where the cached list of homes of [instance] is kept.
  static String homesKey(String instance) => 'p/$instance/homes';

  /// Prefix of the remembered selections of [instance].
  static String selectionsOf(String instance) => '$instance/';

  /// The entry remembering the selected home of [user] on [instance].
  static String selectionKey(String instance, String user) =>
      '${selectionsOf(instance)}$user';

  @override
  bool operator ==(Object other) =>
      other is ScopeKey &&
      other.instance == instance &&
      other.user == user &&
      other.home == home;

  @override
  int get hashCode => Object.hash(instance, user, home);

  @override
  String toString() => 'ScopeKey($instance, $user, $home)';
}
