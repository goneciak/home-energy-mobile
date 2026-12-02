import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/events/data/device_events_read_source.dart';

const eventsDeviceId = '00000000-0000-4000-8000-0000000000b1';
final eventsNow = DateTime.utc(2026, 1, 2, 12);

/// A journal entry received [minutesAgo] before [eventsNow].
DeviceEvent deviceEvent(
  int sourceId, {
  String severity = 'INFO',
  String module = 'NETWORK',
  String code = 'WIFI_CONNECTED',
  int minutesAgo = 5,
  String? payloadHex,
}) => DeviceEvent(
  id: '00000000-0000-4000-8000-${sourceId.toString().padLeft(12, '0')}',
  sourceEventId: '$sourceId',
  deviceTimestampMs: '${sourceId * 1000}',
  severity: severity,
  module: module,
  code: code,
  receivedAt: eventsNow.subtract(Duration(minutes: minutesAgo)),
  payloadHex: payloadHex,
);

/// [count] entries, newest first, with ids [count] down to 1.
List<DeviceEvent> eventsList(int count) => [
  for (var i = count; i >= 1; i--) deviceEvent(i, minutesAgo: count - i + 1),
];

/// Answers like GI Core: the newest `limit` of [all] (newest first).
class FakeEventsSource implements DeviceEventsReadSource {
  new({List<DeviceEvent>? all}) : all = all ?? eventsList(3);

  List<DeviceEvent> all;
  ApiFailure? failure;
  final List<int> limits = [];

  @override
  Future<DeviceEvents> events(String deviceId, {required int limit}) async {
    limits.add(limit);
    if (failure case final failure?) throw failure;
    return DeviceEvents(deviceId: deviceId, events: all.take(limit).toList());
  }
}
