import 'package:freezed_annotation/freezed_annotation.dart';

part 'device_events.freezed.dart';
part 'device_events.g.dart';

/// One entry of the device event journal (`GET /devices/:id/events`).
///
/// [severity], [module] and [code] are kept as text: GI Core validates them
/// only on the way in (a filter) and firmware may add values. [payloadHex]
/// is the raw payload and is not interpreted. [receivedAt] is when GI Core
/// stored the event; [deviceTimestampMs] is the device clock in
/// milliseconds since the device started, which says nothing about the
/// wall clock.
@freezed
abstract class DeviceEvent with _$DeviceEvent {
  const factory({
    required String id,

    /// Position in the device's own journal; a decimal number as text.
    required String sourceEventId,
    required String deviceTimestampMs,
    required String severity,
    required String module,
    required String code,
    required DateTime receivedAt,
    String? payloadHex,
  }) = _DeviceEvent;

  factory fromJson(Map<String, dynamic> json) => _$DeviceEventFromJson(json);
}

/// Answer of `GET /devices/:id/events`: [events] newest first by
/// [DeviceEvent.sourceEventId]. There is no total and no cursor.
@freezed
abstract class DeviceEvents with _$DeviceEvents {
  const factory({
    required String deviceId,
    @Default(<DeviceEvent>[]) List<DeviceEvent> events,
  }) = _DeviceEvents;

  factory fromJson(Map<String, dynamic> json) => _$DeviceEventsFromJson(json);
}

/// Paging rules of the events endpoint: only a `limit` and no cursor, so an
/// answer with `limit` entries may hide older ones that cannot be read.
abstract final class DeviceEventsPaging {
  static const minLimit = 1;
  static const maxLimit = 500;
  static const defaultLimit = 100;

  /// Limits the app steps through, ending at [maxLimit].
  static const List<int> steps = [defaultLimit, 250, maxLimit];

  /// Whether an answer of [count] entries to a request of [limit] may have
  /// left older entries out.
  static bool mayBeTruncated(int count, int limit) => count >= limit;

  /// The limit after [limit], or `null` at [maxLimit].
  static int? nextLimit(int limit) {
    for (final step in steps) {
      if (step > limit) return step;
    }
    return null;
  }
}
