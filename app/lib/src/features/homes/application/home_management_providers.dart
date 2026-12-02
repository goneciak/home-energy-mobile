import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/homes/application/command_guard.dart';
import 'package:gi_home/src/features/homes/application/data_scope.dart';
import 'package:gi_home/src/features/homes/application/home_access_doubts.dart';
import 'package:gi_home/src/features/homes/application/home_context_notifier.dart';
import 'package:gi_home/src/features/homes/data/home_management_source.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'home_management_providers.g.dart';

/// The home endpoints of the saved appliance; only used once signed in, i.e.
/// when a client exists.
@Riverpod(keepAlive: true)
HomeManagementSource homeManagementSource(Ref ref) {
  final client = ref.watch(giCoreClientProvider);
  if (client == null) return const _Detached();
  return GiCoreHomeManagementSource(client, cancelToken: ref.cancelOnDispose());
}

/// `GET /homes/:homeId/members`. Personal data: it lives only while the
/// screen shows it and is read again for another home or user.
///
/// A refusal is passed on as it is (an owner-only list is `403
/// HOME_FORBIDDEN` for everybody else) and counts as a doubt about the
/// access to the home.
@riverpod
Future<List<HomeMember>> homeMembers(Ref ref, String homeId) async {
  final held = ref.holdForScope<List<HomeMember>>();
  if (held != null) return await held;
  final source = ref.watch(homeManagementSourceProvider);
  try {
    return await source.members(homeId);
  } on ApiFailure catch (failure) {
    if (ref.mounted) {
      ref.read(homeAccessDoubtsProvider.notifier).report(failure);
    }
    rethrow;
  }
}

/// Changes of memberships and joining a home. Every call reports to the
/// [CommandGuard] while it runs (the home is not switched under it), never
/// retries, and answers with the failure instead of throwing.
@Riverpod(keepAlive: true)
HomeManagement homeManagement(Ref ref) => HomeManagement._(ref);

final class HomeManagement {
  const new _(this._ref);

  final Ref _ref;

  HomeManagementSource get _source => _ref.read(homeManagementSourceProvider);

  /// Joins the home of [token]. The result is the home and the role there,
  /// or why it failed. The token is not kept.
  Future<({AcceptedInvitation? accepted, ApiFailure? failure})>
  acceptInvitation(String token) async {
    final result = await _write(() => _source.acceptInvitation(token));
    if (result.failure != null) {
      return (accepted: null, failure: result.failure);
    }
    // The new home appears in the user's homes.
    await _ref.read(homeContextProvider.notifier).refresh();
    return (accepted: result.value, failure: null);
  }

  /// Gives [userId] [role] in [homeId]; `null` when it worked.
  Future<ApiFailure?> changeRole(
    String homeId,
    String userId,
    HomeRole role,
  ) async {
    final result = await _write(() => _source.changeRole(homeId, userId, role));
    if (result.failure != null) return result.failure;
    _ref.invalidate(homeMembersProvider(homeId));
    // The role of the user themselves may have changed.
    await _ref.read(homeContextProvider.notifier).refresh();
    return null;
  }

  /// Removes [userId] from [homeId], or the user leaves it when [userId] is
  /// their own; `null` when it worked.
  Future<ApiFailure?> removeMember(
    String homeId,
    String userId, {
    required bool leaving,
  }) async {
    final result = await _write(() => _source.removeMember(homeId, userId));
    if (result.failure != null) return result.failure;
    _ref.invalidate(homeMembersProvider(homeId));
    // Leaving changes the homes of the user.
    if (leaving) await _ref.read(homeContextProvider.notifier).refresh();
    return null;
  }

  Future<({T? value, ApiFailure? failure})> _write<T>(
    Future<T> Function() send,
  ) async {
    final release = _ref.read(commandGuardProvider.notifier).hold();
    try {
      return (value: await send(), failure: null);
    } on ApiFailure catch (failure) {
      _ref.read(homeAccessDoubtsProvider.notifier).report(failure);
      return (value: null, failure: failure);
    } finally {
      release();
    }
  }
}

/// The source while there is no client (see `device_repositories.dart`).
final class _Detached implements HomeManagementSource {
  const new();

  @override
  Object? noSuchMethod(Invocation invocation) =>
      Future<Never>.error(StateError('No appliance profile'));
}
