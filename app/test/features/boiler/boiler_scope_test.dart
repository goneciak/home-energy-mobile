import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/lifecycle/app_foreground.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/boiler/application/boiler_providers.dart';
import 'package:gi_home/src/features/boiler/data/boiler_read_source.dart';
import 'package:gi_home/src/features/homes/application/data_scope.dart';

import '../../support/boiler_fixtures.dart';

/// Answers each configuration read only when the test says so.
class _GatedSource implements BoilerReadSource {
  final List<Completer<BoilerConfig>> calls = [];

  @override
  Future<BoilerConfig> config(String deviceId) {
    final reply = Completer<BoilerConfig>();
    calls.add(reply);
    return reply.future;
  }
}

void main() {
  late _GatedSource source;
  late ProviderContainer container;
  final scope = StateProvider<DataScope>((ref) => const DataScope());

  setUp(() {
    source = _GatedSource();
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        boilerReadSourceProvider.overrideWithValue(source),
        dataScopeProvider.overrideWith((ref) => ref.watch(scope)),
        appForegroundProvider.overrideWithValue(AppForeground()),
        clockProvider.overrideWithValue(() => boilerNow),
      ],
    );
    addTearDown(container.dispose);
  });

  Future<void> switchHome() async {
    container.listen(boilerConfigProvider(boilerDeviceId), (_, _) {});
    await pumpEventQueue();
    expect(source.calls, hasLength(1));

    // A home switch: not ready while the new home loads, then ready.
    container.read(scope.notifier).state = const DataScope(ready: false);
    await pumpEventQueue();
    container.read(scope.notifier).state = const DataScope(homeId: 'b');
    await pumpEventQueue();
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(source.calls, hasLength(2));
  }

  test('an answer for the previous home is dropped', () async {
    await switchHome();

    source.calls[0].complete(boilerConfig());
    await pumpEventQueue();
    expect(container.read(boilerConfigProvider(boilerDeviceId)).data, isNull);

    source.calls[1].complete(boilerConfig(online: false));
    await pumpEventQueue();
    final data = container.read(boilerConfigProvider(boilerDeviceId)).data;
    expect(data?.value.deviceOnline, isFalse);
  });

  for (final failure in <ApiFailure>[
    const ApiFailure.routeAbsent(),
    const ApiFailure.notFound(code: 'DEVICE_NOT_FOUND'),
    const ApiFailure.forbidden(code: 'HOME_FORBIDDEN'),
    const ApiFailure.unreachable(),
  ]) {
    test('a late failure of the previous home is dropped: $failure', () async {
      await switchHome();

      source.calls[0].completeError(failure);
      await pumpEventQueue();

      final state = container.read(boilerConfigProvider(boilerDeviceId));
      expect(state.error, isNull);
      expect(state.data, isNull);
    });
  }
}
