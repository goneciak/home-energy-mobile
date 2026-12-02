import 'package:flutter/foundation.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/appliance/domain/appliance_profile.dart';

/// The GI Home instances saved on this phone and which of them is in use.
@immutable
final class InstanceRegistry {
  /// Instances with a repeated id are left out; an [activeId] that names
  /// none of them falls back to the first.
  factory({List<ApplianceProfile> instances = const [], String? activeId}) {
    final ids = <String>{};
    final unique = List<ApplianceProfile>.unmodifiable([
      for (final instance in instances)
        if (ids.add(instance.profileId)) instance,
    ]);
    return InstanceRegistry._(
      unique,
      ids.contains(activeId) ? activeId : unique.firstOrNull?.profileId,
    );
  }

  const new _(this.instances, this.activeId);

  static const empty = InstanceRegistry._([], null);

  /// In the order they were added.
  final List<ApplianceProfile> instances;
  final String? activeId;

  bool get isEmpty => instances.isEmpty;

  ApplianceProfile? get active =>
      instances.where((i) => i.profileId == activeId).firstOrNull;

  ApplianceProfile? byId(String profileId) =>
      instances.where((i) => i.profileId == profileId).firstOrNull;

  /// The saved instance [probe] reached: the one with its fingerprint, else
  /// one not set up yet that knows the address (the active one first).
  ApplianceProfile? match(ProbeResult probe) {
    final ordered = [?active, ...instances];
    return ordered.where((i) => i.isSameAppliance(probe.setup)).firstOrNull ??
        ordered.where((i) => i.matches(probe)).firstOrNull;
  }

  /// [profile] in place of the instance with its id, or added at the end.
  InstanceRegistry put(ApplianceProfile profile, {bool activate = false}) {
    final known = byId(profile.profileId) != null;
    return InstanceRegistry(
      instances: [
        for (final i in instances)
          if (i.profileId == profile.profileId) profile else i,
        if (!known) profile,
      ],
      activeId: activate ? profile.profileId : activeId,
    );
  }

  InstanceRegistry activate(String profileId) => byId(profileId) == null
      ? this
      : InstanceRegistry(instances: instances, activeId: profileId);

  /// Without [profileId]; removing the active instance activates the first
  /// remaining one.
  InstanceRegistry without(String profileId) => InstanceRegistry(
    instances: [
      for (final i in instances)
        if (i.profileId != profileId) i,
    ],
    activeId: activeId,
  );

  @override
  bool operator ==(Object other) =>
      other is InstanceRegistry &&
      other.activeId == activeId &&
      listEquals(other.instances, instances);

  @override
  int get hashCode => Object.hash(activeId, Object.hashAll(instances));
}
