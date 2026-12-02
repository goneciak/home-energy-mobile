@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/lifecycle/app_foreground.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/events/application/events_providers.dart';
import 'package:gi_home/src/features/events/presentation/device_events_screen.dart';
import 'package:gi_home/src/features/homes/application/permission_providers.dart';

import '../support/events_fixtures.dart';
import '../support/golden.dart';
import '../support/home_access.dart';

/// The device events screen: a journal with every kind of severity, an empty
/// one, a full page that may hide older events and the end of what GI Core
/// can return.
void main() {
  late FakeEventsSource events;

  /// [count] entries ending at the golden "now", cycling through severities.
  List<DeviceEvent> journal(int count) {
    const kinds = [
      ('INFO', 'NETWORK', 'WIFI_CONNECTED'),
      ('WARNING', 'SENSORS', 'SENSOR_TIMEOUT'),
      ('ERROR', 'RELAY', 'RELAY_FEEDBACK_MISMATCH'),
      ('NOTICE', 'CONFIG', 'CONFIG_SYNCED'),
      ('CRITICAL', 'SAFETY', 'OVERTEMPERATURE'),
      ('DEBUG', 'SYSTEM', 'TICK'),
      ('SOMETHING_NEW', 'FUTURE_MODULE', 'X'),
    ];
    return [
      for (var i = 0; i < count; i++)
        deviceEvent(
          count - i,
          severity: kinds[i % kinds.length].$1,
          module: kinds[i % kinds.length].$2,
          code: kinds[i % kinds.length].$3,
        ).copyWith(
          receivedAt: goldenNow.subtract(Duration(minutes: 3 + i * 41)),
        ),
    ];
  }

  void eventsGoldens(
    String description, {
    required String fileName,
    required List<DeviceEvent> Function() all,
  }) => screenGoldens(
    description,
    fileName: fileName,
    screen: () => const DeviceEventsScreen(deviceId: eventsDeviceId),
    prepare: (_) async => events = FakeEventsSource(all: all()),
    overrides: () => [
      deviceEventsReadSourceProvider.overrideWithValue(events),
      deviceHomeIdProvider(eventsDeviceId).overrideWithValue(null),
      currentUserProvider.overrideWithValue(
        const CurrentUser(
          id: 'u1',
          email: 'user@example.com',
          firstName: 'Ola',
          mustChangePassword: false,
          role: UserRole.user,
        ),
      ),
      homesOverride(),
      appForegroundProvider.overrideWithValue(AppForeground()),
      clockProvider.overrideWithValue(() => goldenNow),
    ],
  );

  eventsGoldens(
    'Events: a short journal',
    fileName: 'events_list',
    all: () => journal(9),
  );

  eventsGoldens(
    'Events: an empty journal',
    fileName: 'events_empty',
    all: () => const [],
  );

  eventsGoldens(
    'Events: a full page, older events may exist',
    fileName: 'events_truncated',
    all: () => journal(120),
  );
}
