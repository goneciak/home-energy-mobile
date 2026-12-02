import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';

import 'fake_core_adapter.dart';
import 'fixtures.dart';
import 'golden.dart';
import 'home_access.dart';

CurrentUser roomTestUser(UserRole role) => CurrentUser(
  id: 'u1',
  email: 'a@gihome.test',
  firstName: 'Anna',
  mustChangePassword: false,
  role: role,
);

/// The recorded rooms ("Kotłownia", "Salon") with a description on one.
List<Map<String, Object?>> roomJsonList() => [
  for (final room in fixtureJson('RoomsController_list/seeded.json')! as List)
    {...(room as Map<String, Object?>)},
];

/// A GI Core that serves the room endpoints (and the device list, with
/// `PATCH /devices/:id`) from memory, enforcing what the real one does that
/// the app relies on (unique names, strict bodies), and remembers every
/// request it was sent.
final class RoomsCore {
  new({List<Map<String, Object?>>? rooms}) : rooms = rooms ?? roomJsonList() {
    devicesBody = {...fixtureObject('DevicesController_list/seeded.json')};
    adapter = FakeCoreAdapter({
      'POST /api/v1/auth/login': (_) => jsonReply(
        {'accessToken': 'access', 'expiresIn': 900, 'user': ownerUser},
        headers: {
          'set-cookie': [testSetCookie],
        },
      ),
      'GET /api/v1/rooms': (_) async {
        if (listFailure) {
          return jsonReply(errorEnvelope(500, 'HTTP_500'), status: 500);
        }
        return jsonReply(this.rooms);
      },
      'GET /api/v1/devices': (_) => jsonReply(devicesBody),
      'POST /api/v1/rooms': _create,
    });
    for (final room in this.rooms) {
      _routeRoom(room['id']! as String);
    }
    for (final device in devices) {
      adapter.routes['PATCH /api/v1/devices/${device['id']}'] = (request) =>
          _moveDevice(device, request);
    }
  }

  final List<Map<String, Object?>> rooms;
  late final Map<String, Object?> devicesBody;
  late final FakeCoreAdapter adapter;

  /// `GET /rooms` answers 500 while set.
  bool listFailure = false;

  /// Held writes: complete it to let the write answer.
  Completer<void>? hold;

  /// HTTP status and code of the next write, instead of success.
  (int, String)? writeFailure;

  List<Map<String, Object?>> get devices =>
      (devicesBody['items']! as List).cast<Map<String, Object?>>();

  /// The writes that were sent, `METHOD path`.
  List<String> get writes => [
    for (final route in adapter.requestedRoutes)
      if (!route.startsWith('GET ')) route,
  ];

  /// The body of the last request to [route], as a map.
  Map<String, Object?> bodyOf(String route) =>
      (adapter.requests
                  .lastWhere((r) => '${r.method} ${r.uri.path}' == route)
                  .data!
              as Map)
          .cast<String, Object?>();

  int count(String route) =>
      adapter.requestedRoutes.where((r) => r == route).length;

  void _routeRoom(String id) {
    adapter.routes['PATCH /api/v1/rooms/$id'] = (request) =>
        _update(id, request);
  }

  ResponseBody? _failure() {
    if (writeFailure case (final status, final code)) {
      writeFailure = null;
      return jsonReply(errorEnvelope(status, code), status: status);
    }
    return null;
  }

  Future<ResponseBody> _create(RequestOptions request) async {
    await hold?.future;
    if (_failure() case final failure?) return failure;
    final body = (request.data! as Map).cast<String, Object?>();
    final name = body['name']! as String;
    if (rooms.any((r) => r['name'] == name)) {
      return jsonReply(errorEnvelope(409, 'ROOM_NAME_EXISTS'), status: 409);
    }
    final serial = (rooms.length + 1).toString().padLeft(12, '0');
    final id = '00000000-0000-4000-8000-$serial';
    final room = <String, Object?>{
      'id': id,
      'name': name,
      'description': body['description'],
      'sortOrder': body['sortOrder'] ?? 0,
      'createdAt': '2026-11-18T07:00:00.000Z',
      'updatedAt': '2026-11-18T07:00:00.000Z',
    };
    rooms.add(room);
    _routeRoom(id);
    return jsonReply(room, status: 201);
  }

  Future<ResponseBody> _update(String id, RequestOptions request) async {
    await hold?.future;
    if (_failure() case final failure?) return failure;
    final room = rooms.firstWhere((r) => r['id'] == id);
    final body = (request.data! as Map).cast<String, Object?>();
    final name = body['name'];
    if (name != null && rooms.any((r) => r['name'] == name && r['id'] != id)) {
      return jsonReply(errorEnvelope(409, 'ROOM_NAME_EXISTS'), status: 409);
    }
    room.addAll(body);
    return jsonReply(room);
  }

  Future<ResponseBody> _moveDevice(
    Map<String, Object?> device,
    RequestOptions request,
  ) async {
    await hold?.future;
    if (_failure() case final failure?) return failure;
    final body = (request.data! as Map).cast<String, Object?>();
    if (body.keys.any((key) => key != 'roomId')) {
      return jsonReply(errorEnvelope(400, 'VALIDATION_FAILED'), status: 400);
    }
    device['roomId'] = body['roomId'];
    return jsonReply(device);
  }

  Future<GiCoreClient> client() async {
    final client = GiCoreClient.create(
      address: ApplianceAddress.parse('http://gi-home.local'),
      vault: InMemoryTokenVault(),
      clientInfo: const ClientInfo(appVersion: '0.1.0', platform: 'test'),
      httpClientAdapter: adapter,
      retryBackoff: (_) => Duration.zero,
    );
    await client.login(email: 'a@gihome.test', password: 'Secret123');
    // A client takes a homeId only once its GI Core is proven to have homes;
    // what the app does with them is set by the overrides.
    adapter.routes['GET /api/v1/homes'] = (_) => jsonReply(<Object?>[]);
    await client.homes();
    adapter.requests.clear();
    return client;
  }

  /// A GI Core without homes, unless [homes] says otherwise.
  List<Override> overrides(
    GiCoreClient client,
    UserRole role, {
    Override? homes,
  }) => [
    giCoreClientProvider.overrideWithValue(client),
    currentUserProvider.overrideWithValue(roomTestUser(role)),
    homes ?? homesOverride(),
    clockProvider.overrideWithValue(() => goldenNow),
  ];
}
