import 'package:gi_core_api/gi_core_api.dart';
import 'package:meta/meta.dart';

/// What a device's event journal answered, with the limit it was asked for.
///
/// GI Core answers the newest `limit` events and has no cursor and no total:
/// an answer of exactly `limit` events may have left older ones out, and
/// those cannot be read.
@immutable
final class EventsData {
  const new({required this.events, required this.limit});

  /// Newest first, as GI Core sends them.
  final List<DeviceEvent> events;

  /// The `limit` of the request.
  final int limit;

  /// Whether older events may exist that this answer does not hold.
  bool get mayBeTruncated =>
      DeviceEventsPaging.mayBeTruncated(events.length, limit);

  /// The limit of a larger request, or `null` when [limit] is the most GI
  /// Core allows.
  int? get nextLimit =>
      mayBeTruncated ? DeviceEventsPaging.nextLimit(limit) : null;

  @override
  bool operator ==(Object other) =>
      other is EventsData && other.limit == limit && other.events == events;

  @override
  int get hashCode => Object.hash(limit, events);
}

/// How serious a [DeviceEvent] is, from its `severity` text.
enum EventSeverity {
  trace,
  debug,
  info,
  notice,
  warning,
  error,
  critical,
  fatal,
  unknown;

  /// The severity named [text]; anything GI Core may add later is
  /// [unknown].
  static EventSeverity parse(String text) {
    for (final severity in values) {
      if (severity != unknown && severity.name.toUpperCase() == text) {
        return severity;
      }
    }
    return unknown;
  }

  /// Whether the event asks for attention (a warning or worse).
  bool get needsAttention => switch (this) {
    warning || error || critical || fatal => true,
    _ => false,
  };
}
