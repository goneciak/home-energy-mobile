import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:gi_core_api/src/catalog/endpoints.dart';
import 'package:gi_core_api/src/failures/api_failure.dart';
import 'package:gi_core_api/src/http/interceptors.dart';
import 'package:gi_core_api/src/http/transport_policy.dart';
import 'package:gi_core_api/src/probe/appliance_address.dart';
import 'package:gi_core_api/src/remote/remote_gateway_adapter.dart';

/// An adapter whose closing must not affect a second one of the same kind:
/// `GiCoreClient` gives its session [Dio] a [fork].
abstract interface class ForkableAdapter implements HttpClientAdapter {
  HttpClientAdapter fork();
}

/// Which way a request goes.
enum RouteKind {
  /// Directly, in the home network.
  lan,

  /// Through the GI Cloud gateway.
  relay,
}

/// A way to one appliance whose identity has been verified.
final class CoreRoute {
  const new(this.kind, this.address, {this.generation = 0});

  final RouteKind kind;
  final ApplianceAddress address;

  /// Which selection this route came from, so a late failure of an earlier
  /// one changes nothing.
  final int generation;
}

/// Chooses the way of each request of a [RoutedAdapter].
abstract interface class RouteResolver {
  /// A verified route. Throws [ApiFailure] when there is none; nothing has
  /// been sent then.
  Future<CoreRoute> resolve();

  /// A request on [route] did not get through.
  void reportFailure(CoreRoute route);
}

/// Sends each request of a GI Core client on the route [resolver] names: in
/// the home network through [_lan], else through [_relay], so only the latter
/// adds the gateway cookie. The client's base URL is a logical one (the
/// remote address); it is replaced by the route's.
///
/// It never sends anything twice. A request goes out once, on one route;
/// whether to ask again is decided above (reads only).
final class RoutedAdapter implements ForkableAdapter {
  /// Without [lan] the adapter owns a network one, made by [createLan]; an
  /// injected [lan] is left open. The relay is closed with this adapter.
  new(
    this.resolver, {
    required this._relay,
    HttpClientAdapter? lan,
    HttpClientAdapter Function() createLan = IOHttpClientAdapter.new,
  }) : _lan = lan ?? createLan(),
       _createLan = createLan,
       _ownsLan = lan == null;

  final RouteResolver resolver;
  final HttpClientAdapter _relay;
  final HttpClientAdapter _lan;
  final HttpClientAdapter Function() _createLan;
  final bool _ownsLan;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final CoreRoute route;
    try {
      route = await _resolve(options, cancelFuture);
    } on ApiFailure catch (failure) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        error: failure,
      );
    }
    final relayed = route.kind == RouteKind.relay;
    if (relayed && options.endpoint == GiEndpoints.notificationsStream) {
      // The gateway does not carry event streams.
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        error: const ApiFailure.unreachable(
          reason: RemoteFailureReasons.unavailable,
        ),
      );
    }
    final routed = options.copyWith(
      baseUrl: route.address.apiBaseUrl.toString(),
    );
    // The policy interceptor only saw the logical address.
    final uri = routed.uri;
    if (!TransportPolicy.allows(uri) || uri.host != route.address.origin.host) {
      throw DioException(
        requestOptions: options,
        error: ApiFailure.insecureTransport(host: uri.host),
      );
    }
    try {
      final response = await (relayed ? _relay : _lan).fetch(
        routed,
        requestStream,
        cancelFuture,
      );
      // The gateway's own "appliance does not answer".
      if (relayed &&
          response.statusCode == 503 &&
          (response.headers['content-type']?.join() ?? '').startsWith(
            'text/html',
          )) {
        resolver.reportFailure(route);
      }
      return response;
    } on DioException catch (e) {
      if (_isTransportFailure(e)) resolver.reportFailure(route);
      // Callers, a GET replay included, keep the logical request.
      throw e.copyWith(requestOptions: options);
    } on Exception {
      resolver.reportFailure(route);
      rethrow;
    }
  }

  Future<CoreRoute> _resolve(
    RequestOptions options,
    Future<void>? cancelFuture,
  ) => cancelFuture == null
      ? resolver.resolve()
      : Future.any([
          resolver.resolve(),
          cancelFuture.then<CoreRoute>(
            (_) => throw DioException.requestCancelled(
              requestOptions: options,
              reason: null,
            ),
          ),
        ]);

  static bool _isTransportFailure(DioException e) => switch (e.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.connectionError ||
    DioExceptionType.unknown => true,
    _ => false,
  };

  @override
  RoutedAdapter fork() => RoutedAdapter(
    resolver,
    relay: switch (_relay) {
      final ForkableAdapter relay => relay.fork(),
      final relay => relay,
    },
    lan: _ownsLan ? null : _lan,
    createLan: _createLan,
  );

  @override
  void close({bool force = false}) {
    if (_ownsLan) _lan.close(force: force);
    _relay.close(force: force);
  }
}
