import 'package:gi_core_api/gi_core_api.dart';

/// Whether [detail] is a GI Boiler: GI Core has no device type for it, so it
/// is recognised by the entities the firmware publishes (`device.mode`,
/// `config.revision`, `shadow.*` or `boiler.temp_*` keys).
bool isGiBoiler(DeviceDetail detail) => detail.entities.any((entity) {
  final name = entity.sourceName;
  return name == 'device.mode' ||
      name == 'config.revision' ||
      name.startsWith('shadow.') ||
      name.startsWith('boiler.temp_');
});
