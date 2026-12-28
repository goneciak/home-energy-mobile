import 'dart:async';

import 'package:dio/dio.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_core_api/src/http/dio_factory.dart';
import 'package:test/test.dart';

import 'support/fake_core.dart';

const _home = '00000000-0000-4000-8000-000000000001';

void main() {
  late FakeCore core;
  late GiCoreClient client;
  late List<ApiFailure> observed;

  FakeResponse homesOk() => FakeResponse.json(
    fixtureJson('HomesController_list/owner.json', ref: homesBackendRef),
  );

  void on(String method, String path, String fixture, {int status = 200}) =>
      core.on(
        method,
        path,
        (_) => FakeResponse.json(
          fixtureJson(fixture, ref: homesBackendRef),
          status: status,
        ),
      );

  setUp(() async {
    core = FakeCore();
    observed = [];
    client = testClient(
      core,
      decodeMode: DecodeMode.strict,
      onFailure: observed.add,
      etagCache: EtagCache(),
    );
    core.on(
      'POST',
      '/auth/login',
      (_) => FakeResponse.json(
        loginBody(),
        headers: {
          'set-cookie': [setCookieFor(testCookieValue1)],
        },
      ),
    );
    await client.login(email: 'a@b.c', password: 'pw');
  });

  tearDown(() => client.close());

  group('catalog', () {
    test('exactly these endpoints declare homeId', () {
      Set<Endpoint> declaring(HomeScope scope) => {
        for (final e in GiEndpoints.all)
          if (e.homeScope == scope) e,
      };

      expect(declaring(HomeScope.query), {
        GiEndpoints.devicesList,
        GiEndpoints.roomsList,
        GiEndpoints.automationsList,
        GiEndpoints.weatherCurrent,
        GiEndpoints.weatherHourly,
        GiEndpoints.weatherDaily,
        GiEndpoints.weatherRefresh,
        GiEndpoints.solarCurrent,
        GiEndpoints.pvForecast,
        GiEndpoints.notificationsList,
        GiEndpoints.notificationsUnreadCount,
        GiEndpoints.notificationsReadAll,
      });
      expect(declaring(HomeScope.body), {
        GiEndpoints.roomsCreate,
        GiEndpoints.deviceHomeAssign,
        GiEndpoints.devicePairingClaim,
      });
      expect(GiEndpoints.homesList.allows(UserRole.user), isTrue);
      expect(GiEndpoints.homesList.allows(UserRole.service), isTrue);
      expect(GiEndpoints.homesList.addedIn, homesBackendRef);
    });

    test('a homeId is refused where the endpoint does not declare it', () {
      final dio = Dio();
      for (final endpoint in GiEndpoints.all) {
        final params = {
          'id': 'a',
          'entityId': 'b',
          'homeId': 'c',
          'userId': 'd',
          'deviceId': 'e',
        };
        if (endpoint.path.contains('{scheduleId}') ||
            endpoint.path.contains('{sessionId}')) {
          continue;
        }
        if (endpoint.homeScope != HomeScope.query) {
          expect(
            () => sendEndpoint(
              dio,
              endpoint,
              pathParams: params,
              query: {'homeId': _home},
            ),
            throwsArgumentError,
            reason: '$endpoint',
          );
        }
        if (endpoint.homeScope != HomeScope.body) {
          expect(
            () => sendEndpoint(
              dio,
              endpoint,
              pathParams: params,
              data: {'homeId': _home},
            ),
            throwsArgumentError,
            reason: '$endpoint',
          );
        }
      }
      dio.close();
    });
  });

  group('detection', () {
    test('classifies the three outcomes', () {
      expect(classifyHomeSupport(null), HomeSupport.supported);
      expect(
        classifyHomeSupport(const ApiFailure.routeAbsent()),
        HomeSupport.unsupported,
      );
      for (final failure in const [
        ApiFailure.unreachable(),
        ApiFailure.timeout(),
        ApiFailure.server(statusCode: 500),
        ApiFailure.forbidden(code: 'HTTP_403'),
        ApiFailure.notFound(code: 'HOME_NOT_FOUND'),
        ApiFailure.cancelled(),
      ]) {
        expect(classifyHomeSupport(failure), HomeSupport.unknown);
      }
    });

    test('200 means supported, an empty list included', () async {
      expect(client.homeSupport, HomeSupport.unknown);
      core.on('GET', '/homes', (_) => FakeResponse.json(<Object>[]));

      final found = await client.discoverHomes();

      expect(found.support, HomeSupport.supported);
      expect(found.homes, isEmpty);
      expect(found.failure, isNull);
      expect(client.homeSupport, HomeSupport.supported);
    });

    test('decodes the recorded list', () async {
      core.on('GET', '/homes', (_) => homesOk());

      final homes = await client.homes();

      expect(homes.map((h) => h.name), ['Dom', 'Domek letniskowy']);
      expect(homes.first.id, _home);
      expect(homes.first.role, HomeRole.owner);
    });

    test('an unknown role is tolerated', () {
      final home = HomeSummary.fromJson({
        'id': _home,
        'name': 'Dom',
        'role': 'GUEST',
      });

      expect(home.role, HomeRole.unknown);
    });

    test('the recorded HTTP_404 of an older Core means unsupported', () async {
      core.on(
        'GET',
        '/homes',
        (_) => FakeResponse.json(
          fixtureJson('HomesController_list/error_route_absent.json'),
          status: 404,
        ),
      );

      final found = await client.discoverHomes();

      expect(found.support, HomeSupport.unsupported);
      expect(found.failure, isNull);
      expect(client.homeSupport, HomeSupport.unsupported);
      await expectLater(client.homes(), throwsA(isA<RouteAbsentFailure>()));
    });

    test('any other failure proves nothing and keeps the verdict', () async {
      core.on('GET', '/homes', (_) => FakeResponse.error(500, 'HTTP_500'));

      final found = await client.discoverHomes();

      expect(found.support, HomeSupport.unknown);
      expect(found.failure, isA<ServerFailure>());
      expect(client.homeSupport, HomeSupport.unknown);

      core.on('GET', '/homes', (_) => homesOk());
      await client.discoverHomes();
      core.on('GET', '/homes', (_) => FakeResponse.error(500, 'HTTP_500'));
      await client.discoverHomes();
      expect(client.homeSupport, HomeSupport.supported);
    });

    test('the verdict is dropped when the session ends', () async {
      core
        ..on('GET', '/homes', (_) => homesOk())
        ..on('POST', '/auth/logout', (_) => FakeResponse.empty());
      await client.homes();

      await client.logout();
      await Future<void>.delayed(Duration.zero);

      expect(client.homeSupport, HomeSupport.unknown);
    });
  });

  group('homeId', () {
    Future<void> everyScopedCall(String? homeId) async {
      Future<void> ignore(Future<Object?> call) =>
          call.then<void>((_) {}, onError: (Object _) {});
      await ignore(client.devices(homeId: homeId));
      await ignore(client.rooms(homeId: homeId));
      await ignore(client.automations(homeId: homeId));
      await ignore(client.weatherCurrent(homeId: homeId));
      await ignore(client.weatherHourly(homeId: homeId));
      await ignore(client.weatherDaily(homeId: homeId));
      await ignore(client.solarCurrent(homeId: homeId));
      await ignore(client.pvForecast(homeId: homeId));
      await ignore(client.createRoom('Salon', homeId: homeId));
    }

    List<FakeRequest> afterLogin() => [
      for (final r in core.requests)
        if (!r.path.endsWith('/auth/login') && !r.path.endsWith('/homes')) r,
    ];

    for (final support in [HomeSupport.unknown, HomeSupport.unsupported]) {
      test(
        'is refused before sending while support is ${support.name}',
        () async {
          if (support == HomeSupport.unsupported) await client.discoverHomes();
          expect(client.homeSupport, support);

          for (final call in <void Function()>[
            () => client.devices(homeId: _home),
            () => client.rooms(homeId: _home),
            () => client.automations(homeId: _home),
            () => client.weatherCurrent(homeId: _home),
            () => client.weatherHourly(homeId: _home),
            () => client.weatherDaily(homeId: _home),
            () => client.solarCurrent(homeId: _home),
            () => client.pvForecast(homeId: _home),
            () => client.createRoom('Salon', homeId: _home),
          ]) {
            expect(call, throwsArgumentError);
          }
          expect(afterLogin(), isEmpty);

          await everyScopedCall(null);
          for (final request in afterLogin()) {
            expect(request.options.uri.query, isNot(contains('homeId')));
            expect(request.body ?? '', isNot(contains('homeId')));
          }
        },
      );
    }

    test('is sent as query or body when supported and given', () async {
      core.on('GET', '/homes', (_) => homesOk());
      await client.homes();

      await everyScopedCall(_home);

      final sent = afterLogin();
      expect(sent.map((r) => r.route).toSet(), hasLength(9));
      for (final request in sent) {
        if (request.method == 'POST') {
          expect(request.json, {'name': 'Salon', 'homeId': _home});
          expect(request.options.uri.query, isEmpty);
        } else {
          expect(request.options.uri.queryParameters['homeId'], _home);
        }
      }
    });

    test('is not remembered: the next call without it sends none', () async {
      core.on('GET', '/homes', (_) => homesOk());
      await client.homes();
      await everyScopedCall(_home);
      core.requests.clear();

      await everyScopedCall(null);

      for (final request in core.requests) {
        expect(request.options.uri.query, isNot(contains('homeId')));
        expect(request.body ?? '', isNot(contains('homeId')));
      }
    });

    test('an empty id is refused', () async {
      core.on('GET', '/homes', (_) => homesOk());
      await client.homes();

      expect(() => client.rooms(homeId: ''), throwsArgumentError);
    });

    test('ETags are kept per home', () async {
      core
        ..on('GET', '/homes', (_) => homesOk())
        ..on(
          'GET',
          '/devices',
          (_) => FakeResponse.json(
            fixtureJson(
              'DevicesController_list/seeded.json',
              ref: homesBackendRef,
            ),
            headers: {
              'etag': ['W/"1"'],
            },
          ),
        );
      await client.homes();

      await client.devices(homeId: _home);
      await client.devices(homeId: 'other');
      await client.devices();
      await client.devices(homeId: _home);

      expect(
        core
            .requestsTo('GET', '/devices')
            .map((r) => r.header('if-none-match')),
        [null, null, null, 'W/"1"'],
      );
    });
  });

  group('cancellation', () {
    test('a cancelled read fails as cancelled, is not retried and is not '
        'counted as a failure', () async {
      final held = Completer<FakeResponse>();
      final sent = Completer<void>();
      core.on('GET', '/rooms', (_) {
        sent.complete();
        return held.future;
      });
      final cancel = CancelToken();

      final read = client.rooms(cancelToken: cancel);
      final result = expectLater(read, throwsA(isA<CancelledFailure>()));
      await sent.future;
      cancel.cancel();
      await result;
      held.complete(FakeResponse.json(<Object>[]));

      expect(core.requestsTo('GET', '/rooms'), hasLength(1));
      expect(observed, isEmpty);
    });
  });

  group('failures', () {
    Future<List<HomeAccessChange>> changesDuring(
      Future<Object?> Function() call,
      Matcher matcher,
    ) async {
      final changes = <HomeAccessChange>[];
      final subscription = client.homeAccessChanges.listen(changes.add);
      await expectLater(call(), throwsA(matcher));
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();
      return changes;
    }

    setUp(() async {
      core.on('GET', '/homes', (_) => homesOk());
      await client.homes();
    });

    test('HOME_REQUIRED is a 422 and signals no access change', () async {
      on(
        'GET',
        '/weather/current',
        'EnvironmentController_current/error_home_required.json',
        status: 422,
      );

      final changes = await changesDuring(
        client.weatherCurrent,
        isA<DomainFailure>()
            .having((f) => f.code, 'code', GiErrorCodes.homeRequired)
            .having((f) => f.isHomeRequired, 'required', isTrue)
            .having((f) => f.isHomeAccessFailure, 'access', isFalse),
      );

      expect(changes, isEmpty);
    });

    test('HOME_NOT_FOUND signals the home of the refused read', () async {
      on(
        'GET',
        '/weather/current',
        'EnvironmentController_current/error_home_not_found.json',
        status: 404,
      );

      final changes = await changesDuring(
        () => client.weatherCurrent(homeId: _home),
        isA<NotFoundFailure>().having(
          (f) => f.isHomeAccessFailure,
          'access',
          isTrue,
        ),
      );

      expect(changes, [
        HomeAccessChange(
          code: GiErrorCodes.homeNotFound,
          endpointId: GiEndpoints.weatherCurrent.id,
          homeId: _home,
        ),
      ]);
    });

    test('HOME_FORBIDDEN signals once, without retrying the write or '
        'reloading the user', () async {
      on(
        'POST',
        '/rooms',
        'RoomsController_create/error_home_forbidden.json',
        status: 403,
      );

      final changes = await changesDuring(
        () => client.createRoom('Salon', homeId: _home),
        isA<ForbiddenFailure>().having(
          (f) => f.isHomeAccessFailure,
          'access',
          isTrue,
        ),
      );

      expect(changes.single.homeId, _home);
      expect(changes.single.code, GiErrorCodes.homeForbidden);
      expect(core.requestsTo('POST', '/rooms'), hasLength(1));
      expect(core.requestsTo('GET', '/auth/me'), isEmpty);
    });

    test('an instance-role 403 is not a home access failure', () async {
      core.on('POST', '/rooms', (_) => FakeResponse.error(403, 'HTTP_403'));

      final changes = await changesDuring(
        () => client.createRoom('Salon'),
        isA<ForbiddenFailure>().having(
          (f) => f.isHomeAccessFailure,
          'access',
          isFalse,
        ),
      );

      expect(changes, isEmpty);
    });
  });

  group('models', () {
    test('responses of a Core with homes decode strictly', () async {
      core.on('GET', '/homes', (_) => homesOk());
      await client.homes();
      on('GET', '/rooms', 'RoomsController_list/seeded.json');
      on('POST', '/rooms', 'RoomsController_create/created.json', status: 201);
      on('PATCH', '/rooms/r', 'RoomsController_update/renamed.json');
      on('GET', '/devices', 'DevicesController_list/seeded.json');
      on('GET', '/devices/d', 'DevicesController_get/fake_esphome.json');
      on('GET', '/devices/e', 'DevicesController_get/no_room_no_entities.json');
      on('PATCH', '/devices/d', 'DevicesController_update/resumed.json');
      on('GET', '/automations', 'AutomationsController_list/one_rule.json');
      on(
        'PATCH',
        '/automations/a/enabled',
        'AutomationsController_setEnabled/disabled.json',
      );
      on(
        'GET',
        '/appliance/updates/status',
        'ApplianceUpdateController_getStatus/unconfigured.json',
      );

      expect((await client.rooms()).map((r) => r.homeId), contains(_home));
      expect((await client.createRoom('Fixture')).homeId, _home);
      expect((await client.updateRoom('r', name: 'x')).homeId, _home);
      expect((await client.devices()).items.first.homeId, _home);
      expect((await client.device('d')).homeId, _home);
      expect((await client.device('e')).homeId, _home);
      expect(
        (await client.setHeatingSuspended('d', suspended: false)).homeId,
        _home,
      );
      expect((await client.automations()).single.homeId, _home);
      expect(
        (await client.setAutomationEnabled('a', enabled: false)).homeId,
        _home,
      );
      final status = await client.applianceUpdateStatus();
      expect(status.history, isEmpty);
      expect(status.busy, isNull);
      expect(status.updaterConfigured, isFalse);
    });

    test('update history and a running operation decode', () {
      final json = <String, dynamic>{
        'configured': true,
        'lastCheck': null,
        'lastInstall': null,
        'lastError': null,
        'updaterConfigured': true,
        'busy': 'install',
        'history': [
          {
            'at': '2026-11-30T10:00:00.000Z',
            'kind': 'check',
            'outcome': 'ok',
            'service': null,
            'channel': 'stable',
            'durationMs': 1200,
            'detail': null,
          },
        ],
      };

      final status = ApplianceUpdateStatus.fromJson(json);

      expect(status.busy, UpdateOperation.install);
      expect(status.history!.single.kind, UpdateOperation.check);
      expect(unknownJsonFields(json, status.toJson()), isEmpty);
      expect(
        ApplianceUpdateStatus.fromJson({...json, 'busy': 'rollback'}).busy,
        UpdateOperation.unknown,
      );
    });

    test('an older Core, without the new fields, still decodes', () {
      final status = ApplianceUpdateStatus.fromJson({'configured': false});
      final room = Room.fromJson(
        (fixtureJson('RoomsController_list/seeded.json')! as List).first
            as Map<String, dynamic>,
      );

      expect(status.history, isNull);
      expect(status.updaterConfigured, isNull);
      expect(room.homeId, isNull);
    });
  });
}
