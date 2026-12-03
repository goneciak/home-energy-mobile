import 'package:gi_core_api/gi_core_api.dart';

/// The model GI Core gives a GI Boiler it paired by code.
const giBoilerModel = 'GI Boiler';

/// Whether a device of [model] talking [mode] is a GI Boiler by what GI Core
/// recorded when it was paired; true already before its first report.
bool isPairedGiBoiler(String? model, CommunicationMode mode) =>
    model == giBoilerModel && mode == CommunicationMode.giEdgeV1;

/// Whether [detail] is a GI Boiler: GI Core has no device type for it, so it
/// is recognised by its model and GI Edge mode ([isPairedGiBoiler]) or by the
/// entities the firmware publishes (`device.mode`, `config.revision`,
/// `shadow.*` or `boiler.temp_*` keys).
bool isGiBoiler(DeviceDetail detail) =>
    isPairedGiBoiler(detail.model, detail.communicationMode) ||
    detail.entities.any((entity) {
      final name = entity.sourceName;
      return name == 'device.mode' ||
          name == 'config.revision' ||
          name.startsWith('shadow.') ||
          name.startsWith('boiler.temp_');
    });
