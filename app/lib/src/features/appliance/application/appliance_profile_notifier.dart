import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/appliance/data/instance_store.dart';
import 'package:gi_home/src/features/appliance/domain/appliance_profile.dart';
import 'package:gi_home/src/features/appliance/domain/instance_registry.dart';
import 'package:gi_home/src/features/demo/application/demo_mode.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'appliance_profile_notifier.g.dart';

@Riverpod(keepAlive: true)
InstanceStore instanceStore(Ref ref) =>
    InstanceStore(ref.watch(sharedPreferencesProvider));

/// The saved GI Home instances. Demo mode never changes them.
///
/// Switching and removing go through `InstanceConnectionManager`, which also
/// takes care of sessions and cached data.
@Riverpod(keepAlive: true)
class SavedInstances extends _$SavedInstances {
  @override
  InstanceRegistry build() => ref.watch(instanceStoreProvider).read();

  /// Saves [profile] in place of the instance with its id, or adds it.
  Future<void> put(ApplianceProfile profile, {bool activate = false}) =>
      _save(state.put(profile, activate: activate));

  /// Applies [update] to the instance [profileId]; nothing happens when it
  /// is no longer saved, so a late answer never brings one back.
  Future<void> change(
    String profileId,
    ApplianceProfile Function(ApplianceProfile current) update,
  ) async {
    final current = state.byId(profileId);
    if (current == null) return;
    await _save(state.put(update(current)));
  }

  Future<void> activate(String profileId) => _save(state.activate(profileId));

  Future<void> remove(String profileId) => _save(state.without(profileId));

  /// The state changes at once, so updates made while an earlier write is
  /// still in flight (login and the session stream both record the user)
  /// build on each other instead of overwriting.
  Future<void> _save(InstanceRegistry next) async {
    if (next == state) return;
    state = next;
    await ref.read(instanceStoreProvider).write(next);
  }
}

/// The GI Home in use (the active one of [savedInstancesProvider]); `null`
/// until the user connects.
///
/// In demo mode it is the demo appliance's profile, held in memory: changes
/// are never stored, and the saved instances are left as they were.
///
/// Updates that answer a request name the instance it was sent to
/// (`profileId`): after a switch they never touch the one now in use.
@Riverpod(keepAlive: true)
class ApplianceProfileNotifier extends _$ApplianceProfileNotifier {
  @override
  ApplianceProfile? build() {
    final demo = ref.watch(demoModeProvider);
    if (demo != null) return demo.profile;
    return ref.watch(savedInstancesProvider.select((saved) => saved.active));
  }

  SavedInstances get _saved => ref.read(savedInstancesProvider.notifier);

  /// Whether the saved instance [profileId] is reached through GI Cloud.
  bool isRemote(String profileId) =>
      ref.read(savedInstancesProvider).byId(profileId)?.remote != null;

  /// Saves the appliance confirmed on the connect screen and puts it in use.
  /// [cleartextNoticeShown]: the confirmation showed the one-time
  /// "not encrypted" notice (plan §9.4).
  ///
  /// A saved instance it belongs to ([InstanceRegistry.match]) keeps its id
  /// and so its stored session; the confirmed address becomes its active
  /// one. Any other appliance is added as a new instance.
  Future<void> connect(
    ProbeResult probe, {
    bool cleartextNoticeShown = false,
  }) => _saved.put(
    connected(probe, cleartextNoticeShown: cleartextNoticeShown),
    activate: true,
  );

  /// What [connect] would save.
  ApplianceProfile connected(
    ProbeResult probe, {
    bool cleartextNoticeShown = false,
  }) {
    final known = ref.read(savedInstancesProvider).match(probe);
    final next = known == null
        ? ApplianceProfile.fromProbe(
            probe,
            cleartextNoticeShown: cleartextNoticeShown,
          )
        : known
              .movedTo(probe.address.origin.toString())
              .withSetup(probe.setup)
              .copyWith(
                cleartextNoticeShown:
                    known.cleartextNoticeShown || cleartextNoticeShown,
              );
    return next;
  }

  /// The appliance answers on [origin] now (plan §9.3: found with the same
  /// fingerprint under its `.local` name): the profile follows it silently
  /// and keeps its session.
  Future<void> rebind(String origin, {String? profileId}) => _change(
    profileId,
    (profile) => profile.baseUrl == origin ? profile : profile.movedTo(origin),
  );

  /// Stores the fingerprint after the appliance has been set up. Returns
  /// `false`, changing nothing, when [setup] is another saved instance
  /// answering on this one's address.
  Future<bool> applySetup(SetupStatus setup, {String? profileId}) async {
    final id = profileId ?? state?.profileId;
    if (id == null) return true;
    final saved = ref.read(savedInstancesProvider);
    final taken =
        saved.byId(id) != null &&
        saved.instances.any(
          (i) => i.profileId != id && i.isSameAppliance(setup),
        );
    if (taken) return false;
    await _change(id, (profile) => profile.withSetup(setup));
    return true;
  }

  /// Follows a rename of the appliance reported by the session's fingerprint
  /// check (plan §9.3).
  Future<void> applyRename(String deviceName, {String? profileId}) =>
      _change(profileId, (profile) => profile.renamedTo(deviceName));

  /// Marks the appliance as reset (it reports `initialized: false`), which
  /// routes to the setup-required screen. Use `forgetResetAppliance`, which
  /// also wipes the session the reset made worthless.
  Future<void> markReset({String? profileId}) =>
      _change(profileId, (profile) => profile.asReset());

  /// After a login: pre-fills the next login with [email] and records the
  /// user (plan §7.1).
  Future<void> rememberUser({
    required String email,
    required String userId,
    String? profileId,
  }) => _change(
    profileId,
    (profile) => profile.copyWith(lastUserEmail: email, lastUserId: userId),
  );

  /// Records the signed-in user after `GET /auth/me` or a restore.
  Future<void> rememberUserId(String userId, {String? profileId}) =>
      _change(profileId, (profile) => profile.copyWith(lastUserId: userId));

  /// "Zmień użytkownika" (plan §7.8): unlike a logout, the next login starts
  /// with an empty email field and no user is remembered.
  Future<void> forgetUser() => _change(
    null,
    (profile) => profile.copyWith(lastUserEmail: null, lastUserId: null),
  );

  /// Changes the instance [profileId] (the one in use without it). The demo
  /// profile changes in memory only.
  Future<void> _change(
    String? profileId,
    ApplianceProfile Function(ApplianceProfile profile) update,
  ) async {
    final inUse = state;
    final id = profileId ?? inUse?.profileId;
    if (id == null) return;
    final demo = ref.read(demoModeProvider);
    if (demo != null && id == demo.profile.profileId) {
      if (inUse != null) state = update(inUse);
      return;
    }
    await _saved.change(id, update);
  }
}
