import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/settings/domain/update_badge_state.dart';

ApplianceUpdateStatus status({
  bool configured = true,
  bool? updateAvailable,
  List<Map<String, Object?>> services = const [],
  String? lastError,
}) => ApplianceUpdateStatus.fromJson({
  'configured': configured,
  'lastCheck': updateAvailable == null
      ? null
      : {
          'checkedAt': '2026-11-20T07:45:00.000Z',
          'channel': 'stable',
          'updateAvailable': updateAvailable,
          'services': services,
        },
  'lastInstall': null,
  'lastError': lastError,
});

Map<String, Object?> service(
  String name, {
  required bool available,
  String? running,
  String? next,
}) => {
  'service': name,
  'channel': 'stable',
  'updateAvailable': available,
  'runningVersion': running,
  'availableVersion': next,
};

void main() {
  group('UpdateBadgeState.from', () {
    test('no last check is unknown', () {
      expect(UpdateBadgeState.from(status()), isA<UpdatesUnknown>());
    });

    test('an unconfigured appliance is unknown even with a check', () {
      final state = UpdateBadgeState.from(
        status(configured: false, updateAvailable: true),
      );
      expect(state, isA<UpdatesUnknown>());
      expect(state.isAvailable, isFalse);
    });

    test('a check without an update is up to date, with its time', () {
      final state = UpdateBadgeState.from(status(updateAvailable: false));
      expect(state, isA<UpdatesUpToDate>());
      expect(
        (state as UpdatesUpToDate).checkedAt,
        DateTime.utc(2026, 11, 20, 7, 45),
      );
      expect(state.isAvailable, isFalse);
    });

    test('an update lists only the services that have one', () {
      final state = UpdateBadgeState.from(
        status(
          updateAvailable: true,
          services: [
            service(
              'gi-core',
              available: true,
              running: '1.4.0',
              next: '1.5.0',
            ),
            service('gi-ui', available: false, running: '1.4.0', next: '1.4.0'),
          ],
        ),
      );
      expect(state.isAvailable, isTrue);
      final available = state as UpdatesAvailable;
      expect(available.services.map((s) => s.service), ['gi-core']);
      expect(available.services.single.availableVersion, '1.5.0');
    });

    test('an update without per-service detail is still available', () {
      final state = UpdateBadgeState.from(status(updateAvailable: true));
      expect(state.isAvailable, isTrue);
      expect((state as UpdatesAvailable).services, isEmpty);
    });

    test('missing versions are carried as null', () {
      final state = UpdateBadgeState.from(
        status(
          updateAvailable: true,
          services: [service('gi-core', available: true, next: '  ')],
        ),
      );
      final first = (state as UpdatesAvailable).services.single;
      expect(first.runningVersion, isNull);
      expect(first.availableVersion, '  ');
    });

    test('a stale lastError never makes an update available', () {
      final state = UpdateBadgeState.from(
        status(updateAvailable: false, lastError: 'registry unreachable'),
      );
      expect(state.isAvailable, isFalse);
    });
  });
}
