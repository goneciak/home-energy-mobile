import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/boiler/domain/boiler_device.dart';
import 'package:gi_home/src/features/boiler/domain/boiler_snapshot.dart';
import 'package:gi_home/src/features/demo/data/demo_core.dart';

const _boiler = '9d3c6a52-1f0e-4c8b-a6d2-0b7e5f4a1c04';
const _heating = '9d3c6a52-1f0e-4c8b-a6d2-0b7e5f4a1c01';

/// The GI Boiler of the demo: a believable SHADOW device whose readings stay
/// current and whose configuration answers like Core's.
void main() {
  late DateTime now;
  late DemoCore core;

  setUp(() {
    now = DateTime.utc(2026, 11, 20, 8);
    core = DemoCore.fromJsonString(
      File('assets/demo_fixtures/demo_core.json').readAsStringSync(),
      now: () => now,
    );
  });

  Map<String, dynamic> get(String path) {
    final reply = core.handle('GET', '/api/v1$path', null);
    expect(reply.status, 200, reason: '${reply.body}');
    return reply.body! as Map<String, dynamic>;
  }

  DeviceDetail detail() => DeviceDetail.fromJson(get('/devices/$_boiler'));

  test('is recognised as a GI Boiler, the heating controller is not', () {
    expect(isGiBoiler(detail()), isTrue);
    expect(
      isGiBoiler(DeviceDetail.fromJson(get('/devices/$_heating'))),
      isFalse,
    );
  });

  test('its readings are current and it observes in SHADOW mode', () {
    final view = BoilerSnapshot.build(detail: detail(), now: now);

    expect(view.mode, 'SHADOW');
    expect(view.warnings, isEmpty);
    expect(view.boiler.isCurrent, isTrue);
    expect(view.boiler.origin, BoilerOrigin.measured);
    expect(view.state, 'WORKING');
    expect(view.alarms.isClear, isTrue);
    expect(view.fuelEstimateKg.value, 180);
  });

  test('a later request still finds current, slightly moved readings', () {
    final first = BoilerSnapshot.build(detail: detail(), now: now);

    now = now.add(const Duration(minutes: 7, seconds: 13));
    final later = BoilerSnapshot.build(detail: detail(), now: now);

    expect(later.boiler.isCurrent, isTrue);
    expect(later.outdoor.isCurrent, isTrue);
    expect(later.boiler.value, isNot(first.boiler.value));
    expect(later.boiler.value, inInclusiveRange(61.0, 64.0));
  });

  test('boiler/config answers what the device would confirm', () {
    final json = get('/devices/$_boiler/boiler/config');
    final config = BoilerConfig.fromJson(json);

    expect(config.deviceId, _boiler);
    expect(config.supported, isTrue);
    expect(config.mode, 'SHADOW');
    expect(config.deviceOnline, isTrue);
    expect(config.revision, 12);
    expect(config.field('roomSetpoint')?.applied, 22.0);
    expect(config.field('roomSetpoint')?.writable, isFalse);
    expect(config.diagnostics['armed'], false);
    expect(config.weather?.forecastOutdoorC, 3.5);
    // The model knows every field the demo sends.
    expect(unknownJsonFields(json, config.toJson()), isEmpty);
  });

  test('a device that is not a GI Boiler is not supported', () {
    final config = BoilerConfig.fromJson(
      get('/devices/$_heating/boiler/config'),
    );

    expect(config.supported, isFalse);
    expect(config.deviceOnline, isFalse);
    expect(config.revision, isNull);
    expect(config.syncedAt, isNull);
    expect(config.fields, isEmpty);
    expect(config.diagnostics, isEmpty);
    expect(config.weather?.forecastState, isNull);
  });

  test('an unknown device has no configuration', () {
    final reply = core.handle(
      'GET',
      '/api/v1/devices/00000000-0000-4000-8000-000000000000/boiler/config',
      null,
    );

    expect(reply.status, 404);
    expect((reply.body! as Map)['code'], 'DEVICE_NOT_FOUND');
  });

  test('nothing about the boiler can be written', () {
    final reply = core.handle('PUT', '/api/v1/devices/$_boiler/boiler/config', {
      'changes': [
        {'key': 'roomSetpoint', 'value': 25},
      ],
    });

    expect(reply.status, 404);
  });
}
