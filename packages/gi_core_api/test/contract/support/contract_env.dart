import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:test/test.dart';

/// Shared setup of the live contract tests (tag `contract`, the plan's
/// `live`, §17.3).
///
/// Environment:
/// * `GI_CORE_URL`: the Core under test (default `http://localhost:3000`);
///   `tools/dev-up.ps1 -Contract` prints it for a contract stack.
/// * `GI_CORE_URL_B`: a second Core with another `initializedAt`; enables the
///   §9.3 acceptance test.
/// * `GI_EDGE_SIM_CONTROL_URL`: the control surface of the GI Edge simulator
///   as published on the host; when set, the edge device MUST be provisioned
///   (`tools/dev-up.ps1 -Contract -Seed -EdgeSim`).
/// * `FAKE_ESPHOME_URL`: the contract stack's fake device as published on the
///   host; when set, the fake device MUST be provisioned in GI Core and its
///   physical state is checked too.
///
/// Credentials: the owner from `tools/backend/dev.env` (written by
/// `tools/seed_core.dart`), the seeded ADMIN/USER from
/// `tools/seed_accounts.json`, else `tools/seed_accounts.example.json`.
/// They are test values and never printed.
abstract final class ContractEnv {
  static Map<String, String> get _env => Platform.environment;

  static String get coreUrl => _env['GI_CORE_URL'] ?? 'http://localhost:3000';

  static String? get coreUrlB => _nonEmpty(_env['GI_CORE_URL_B']);

  static String? get fakeEsphomeUrl => _nonEmpty(_env['FAKE_ESPHOME_URL']);

  static String? get edgeSimControlUrl =>
      _nonEmpty(_env['GI_EDGE_SIM_CONTROL_URL']);

  static const clientInfo = ClientInfo(
    appVersion: '0.1.0',
    platform: 'Contract; Dart',
  );

  /// Owner e-mail and password, or null without `tools/backend/dev.env`.
  static ({String email, String password})? owner() {
    final file = File('../../tools/backend/dev.env');
    if (!file.existsSync()) return null;
    final values = <String, String>{};
    for (final line in file.readAsLinesSync()) {
      final eq = line.indexOf('=');
      if (line.trimLeft().startsWith('#') || eq <= 0) continue;
      values[line.substring(0, eq).trim()] = line.substring(eq + 1).trim();
    }
    final email = values['GI_DEV_EMAIL'];
    final password = values['GI_DEV_PASSWORD'];
    if (email == null || password == null) return null;
    return (email: email, password: password);
  }

  /// The seeded account with [role] (`ADMIN`, `USER`). The account without a
  /// home of a multi-home seed (`noHome`) is never picked.
  static ({String email, String password}) seededAccount(String role) {
    final account = _accounts().firstWhere(
      (a) => a['role'] == role && a['noHome'] != true,
    );
    return (
      email: account['email'] as String,
      password: account['password'] as String,
    );
  }

  /// The seeded account that belongs to no home (multi-home seeds only), or
  /// null when the accounts file has none.
  static ({String email, String password})? noHomeAccount() {
    final account = _accounts().where((a) => a['noHome'] == true).firstOrNull;
    if (account == null) return null;
    return (
      email: account['email'] as String,
      password: account['password'] as String,
    );
  }

  static List<Map<String, dynamic>> _accounts() {
    final local = File('../../tools/seed_accounts.json');
    final file = local.existsSync()
        ? local
        : File('../../tools/seed_accounts.example.json');
    final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    return (json['accounts'] as List).cast<Map<String, dynamic>>();
  }

  /// Probes [url]; null when nothing answers as GI Core.
  static Future<ProbeResult?> probe(String url) async {
    try {
      return await ApplianceProbe(clientInfo: clientInfo).probe(url);
    } on Object {
      return null;
    }
  }

  /// Why the suite cannot run against [probe] of [url], or null when it can.
  /// The Core must be reachable and initialized: an uninitialized Core was
  /// never seeded, and the suite never initializes one itself.
  static String? skipReason(String url, ProbeResult? probe) {
    if (owner() == null) {
      return 'tools/backend/dev.env with GI_DEV_EMAIL/GI_DEV_PASSWORD is '
          'missing (run tools/seed_core.dart)';
    }
    if (probe == null) return 'GI Core is not reachable at $url';
    if (!probe.setup.initialized) {
      return 'GI Core at $url is not initialized (run tools/seed_core.dart '
          '--init)';
    }
    return null;
  }

  static String? _nonEmpty(String? value) =>
      value == null || value.trim().isEmpty ? null : value.trim();
}

/// What the fake device reports in its manifest (tools/fake_esphome).
abstract final class FakeDevice {
  static const manufacturer = 'GI Contract Fakes';
  static const model = 'fake-esphome';

  static bool matches(DeviceListItem device) =>
      device.manufacturer == manufacturer && device.model == model;
}

/// Whether [devices] show a Core seeded for contract use: only a contract
/// stack can provision the fake device (plan D20), so its presence is the
/// guard for tests that change data (switching, strategy, passwords).
bool isContractSeeded(Iterable<DeviceListItem> devices) =>
    devices.any(FakeDevice.matches);

/// Runs [login], waiting out GI Core's login rate limit (5 per minute per
/// IP, `Retry-After` in seconds) once. The suites together stay within the
/// limit; this only absorbs logins made just before (the seeder, an earlier
/// run).
Future<T> respectingLoginLimit<T>(Future<T> Function() login) async {
  try {
    return await login();
  } on RateLimitedFailure catch (failure) {
    final wait =
        (failure.retryAfter ?? const Duration(seconds: 60)) +
        const Duration(seconds: 1);
    printOnFailure('login rate limited; waiting ${wait.inSeconds} s');
    await Future<void>.delayed(wait);
    return await login();
  }
}

/// Name of the second home of a multi-home seed.
const secondHomeName = 'Domek letniskowy';

/// Whether [home] is the first home, which holds the seeded devices. Its name
/// depends on how the Core created it.
bool isDefaultHome(HomeSummary home) => home.name != secondHomeName;

/// The `homeId` [client] has to name for home data: null on a Core without
/// homes and when the signed-in user has at most one home (the server then
/// picks it), else the home with the seeded devices. Also tells the client
/// whether the Core has homes, so call it before passing any `homeId`.
Future<String?> contractHomeId(GiCoreClient client) async {
  final found = await client.discoverHomes();
  expect(found.support, isNot(HomeSupport.unknown), reason: '$found');
  if (found.homes.length < 2) return null;
  return found.homes.singleWhere(isDefaultHome).id;
}

/// Whether the Core under test has homes, as [client] finds out.
Future<bool> coreHasHomes(GiCoreClient client) async {
  final found = await client.discoverHomes();
  expect(found.support, isNot(HomeSupport.unknown), reason: '$found');
  return found.support == HomeSupport.supported;
}

/// A client in strict decoding mode: a field the models do not know fails
/// the call (plan §6.4, §17.3).
GiCoreClient strictClient({
  required ApplianceAddress address,
  required TokenVault vault,
  DateTime? expectedInitializedAt,
  HttpClientAdapter? httpClientAdapter,
  EtagCache? etagCache,
}) => GiCoreClient.create(
  address: address,
  vault: vault,
  clientInfo: ContractEnv.clientInfo,
  expectedInitializedAt: expectedInitializedAt,
  decodeMode: DecodeMode.strict,
  httpClientAdapter: httpClientAdapter,
  etagCache: etagCache,
  etagScope: 'contract',
);

/// `POST /auth/refresh` with [credential] in the form the client sends it
/// (ADR 0020): mobile mode header, cookie and body.
Future<Response<Object?>> rawRefreshWith(
  Dio raw,
  RefreshCredential credential,
) => raw.post<Object?>(
  '/auth/refresh',
  data: {'refreshToken': credential.value},
  options: Options(
    headers: {'x-gi-client': 'mobile', 'cookie': credential.cookieHeader},
  ),
);

/// The refresh token a raw refresh [response] issued: in the body (mobile
/// mode) or as `Set-Cookie` (older Core); null when it issued none.
RefreshCredential? issuedBy(Response<Object?> response) {
  final now = DateTime.now().toUtc();
  if (response.data case {'refreshToken': final String value}) {
    return RefreshCredential(
      transport: RefreshTransport.body,
      value: value,
      obtainedAt: now,
    );
  }
  final selection = RefreshCookieCodec.select(
    response.headers['set-cookie'] ?? const [],
    now: now,
  );
  return selection is RefreshCookieFound ? selection.cookie : null;
}

/// How [client]'s Core hands out refresh tokens to this app: in the body
/// when it has mobile session mode, which came together with homes.
Future<RefreshTransport> expectedTransport(GiCoreClient client) async =>
    await coreHasHomes(client)
    ? RefreshTransport.body
    : RefreshTransport.cookie;

/// A raw Dio on [address]'s API base that never throws on a status code.
Dio rawDio(ApplianceAddress address) => Dio(
  BaseOptions(
    baseUrl: address.apiBaseUrl.toString(),
    validateStatus: (_) => true,
    followRedirects: false,
  ),
);

/// The real network adapter, recording every request it sends (§9.3).
final class RecordingAdapter implements HttpClientAdapter {
  new() : _inner = IOHttpClientAdapter();

  final HttpClientAdapter _inner;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return _inner.fetch(options, requestStream, cancelFuture);
  }

  @override
  void close({bool force = false}) => _inner.close(force: force);
}

/// The value of header [name] in [options], case-insensitively.
Object? headerOf(RequestOptions options, String name) {
  final lower = name.toLowerCase();
  for (final MapEntry(:key, :value) in options.headers.entries) {
    if (key.toLowerCase() == lower) return value;
  }
  return null;
}

/// What the GI Edge simulator's manifest reports (tools/gi_edge_sim).
abstract final class EdgeSimDevice {
  static const manufacturer = 'GI Industries';
  static const model = 'GI Boiler Room Controller';

  static bool matches(DeviceListItem device) =>
      device.manufacturer == manufacturer && device.model == model;
}

/// The simulator's loopback control surface (`GI_EDGE_SIM_CONTROL_URL`,
/// docs/gi-edge-simulator.md). `POST /fake/reset` is not used between tests:
/// it unprovisions the device. [normal] clears every injected failure instead.
final class EdgeSimControl {
  new(String url) : _dio = Dio(BaseOptions(baseUrl: url));

  final Dio _dio;

  Future<Map<String, dynamic>> state() async =>
      (await _dio.get<Map<String, dynamic>>('/fake/state')).data!;

  /// The controller's own view (`device` in `/fake/state`).
  Future<Map<String, dynamic>> device() async =>
      (await state())['device'] as Map<String, dynamic>;

  Future<void> scenario(Map<String, Object?> body) async {
    await _dio.post<Object?>('/fake/scenario', data: body);
  }

  Future<void> normal() => scenario({'mode': 'normal'});

  void close() => _dio.close();
}
