import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:test/test.dart';

const _logical = 'https://appliance.remote.gi.test';

final _lanRoute = CoreRoute(
  RouteKind.lan,
  ApplianceAddress.parse('http://192.168.1.20:3000/gi'),
);
final _relayRoute = CoreRoute(
  RouteKind.relay,
  ApplianceAddress.parse(_logical),
);

final class _Resolver implements RouteResolver {
  CoreRoute route = _lanRoute;
  Future<CoreRoute> Function()? answer;
  final failures = <CoreRoute>[];

  @override
  Future<CoreRoute> resolve() => answer?.call() ?? Future.value(route);

  @override
  void reportFailure(CoreRoute route) => failures.add(route);
}

final class _Adapter implements ForkableAdapter {
  final requests = <RequestOptions>[];
  bool fail = false;
  int closed = 0;
  int forks = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (fail) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'down',
      );
    }
    return ResponseBody.fromString('{}', 200);
  }

  @override
  _Adapter fork() {
    forks++;
    return this;
  }

  @override
  void close({bool force = false}) => closed++;
}

void main() {
  late _Resolver resolver;
  late _Adapter lan;
  late _Adapter relay;
  late RoutedAdapter adapter;

  setUp(() {
    resolver = _Resolver();
    lan = _Adapter();
    relay = _Adapter();
    adapter = RoutedAdapter(resolver, relay: relay, lan: lan);
  });

  RequestOptions request(String method, [String path = '/devices']) =>
      RequestOptions(
        method: method,
        baseUrl: '$_logical/api/v1',
        path: path,
        queryParameters: {'homeId': 'h'},
        headers: {'authorization': 'Bearer t'},
      );

  test(
    'replaces the logical origin, keeping path, query and headers',
    () async {
      await adapter.fetch(request('GET'), null, null);

      final sent = lan.requests.single;
      expect(
        '${sent.uri}',
        'http://192.168.1.20:3000/gi/api/v1/devices?homeId=h',
      );
      expect(sent.headers['authorization'], 'Bearer t');
      expect(relay.requests, isEmpty);
    },
  );

  for (final method in ['POST', 'PUT', 'PATCH', 'DELETE']) {
    test('a $method that fails at home is sent once, never over GI Cloud, '
        'and fails with the logical request', () async {
      lan.fail = true;
      final options = request(method);

      await expectLater(
        adapter.fetch(options, null, null),
        throwsA(
          isA<DioException>().having(
            (e) => e.requestOptions,
            'requestOptions',
            same(options),
          ),
        ),
      );

      expect(lan.requests, hasLength(1));
      expect(relay.requests, isEmpty);
      expect(resolver.failures, [_lanRoute]);
    });
  }

  test('a request over GI Cloud uses only the relay adapter', () async {
    resolver.route = _relayRoute;

    await adapter.fetch(request('GET'), null, null);

    expect(relay.requests.single.uri.host, 'appliance.remote.gi.test');
    expect(lan.requests, isEmpty);
  });

  test('the event stream is refused over GI Cloud', () async {
    resolver.route = _relayRoute;
    final options = request('GET')
      ..extra['gi.endpoint'] = GiEndpoints.notificationsStream;

    await expectLater(
      adapter.fetch(options, null, null),
      throwsA(isA<DioException>()),
    );
    expect(relay.requests, isEmpty);
  });

  test('the transport policy applies to the chosen address', () async {
    resolver.route = CoreRoute(
      RouteKind.lan,
      ApplianceAddress.parse('http://example.com'),
    );

    await expectLater(
      adapter.fetch(request('GET'), null, null),
      throwsA(
        isA<DioException>().having(
          (e) => e.error,
          'error',
          isA<InsecureTransportFailure>(),
        ),
      ),
    );
    expect(lan.requests, isEmpty);
  });

  test('no route: nothing is sent and the reason is kept', () async {
    const failure = ApiFailure.unreachable(
      reason: RemoteFailureReasons.signInRequired,
    );
    resolver.answer = () => Future.error(failure);

    await expectLater(
      adapter.fetch(request('POST'), null, null),
      throwsA(isA<DioException>().having((e) => e.error, 'error', failure)),
    );
    expect(lan.requests, isEmpty);
    expect(relay.requests, isEmpty);
  });

  test('a cancellation ends the wait for a route', () async {
    resolver.answer = () => Completer<CoreRoute>().future;
    final cancel = Completer<void>();
    final result = adapter.fetch(request('GET'), null, cancel.future);
    cancel.complete();

    await expectLater(
      result,
      throwsA(
        isA<DioException>().having(
          (e) => e.type,
          'type',
          DioExceptionType.cancel,
        ),
      ),
    );
  });

  test('a fork forks the relay and leaves injected adapters open', () {
    final fork = adapter.fork();

    fork.close(force: true);

    expect(relay.forks, 1);
    expect(lan.closed, 0);
  });
}
