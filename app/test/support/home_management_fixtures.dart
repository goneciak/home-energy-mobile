import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/homes/application/home_context_notifier.dart';
import 'package:gi_home/src/features/homes/data/home_management_source.dart';
import 'package:gi_home/src/features/homes/domain/home_context.dart';

const selfId = 'user-self';
const homeA = 'home-a';

HomeMember member(
  String id, {
  HomeRole role = HomeRole.member,
  String? first,
  String? last,
  String? email,
}) => HomeMember(
  userId: id,
  role: role,
  email: email ?? '$id@example.test',
  firstName: first,
  lastName: last,
);

/// The owner (the signed-in user), a member with a name and a viewer.
List<HomeMember> sampleMembers({bool secondOwner = false}) => [
  member(
    selfId,
    role: HomeRole.owner,
    first: 'Ola',
    last: 'Owner',
    email: 'ola@example.test',
  ),
  member('anna', first: 'Anna', last: 'Kowalska', email: 'anna@example.test'),
  member('jan', role: HomeRole.viewer, email: 'jan@example.test'),
  if (secondOwner)
    member(
      'ewa',
      role: HomeRole.owner,
      first: 'Ewa',
      email: 'ewa@example.test',
    ),
];

/// Scriptable [HomeManagementSource]: it answers with its current values or
/// throws its failures, and records every call (never the token's use).
class FakeHomeManagement implements HomeManagementSource {
  new({List<HomeMember>? members}) : members_ = members ?? sampleMembers();

  List<HomeMember> members_;
  ApiFailure? membersFailure;
  ApiFailure? writeFailure;
  AcceptedInvitation accepted = const AcceptedInvitation(
    homeId: 'home-b',
    role: HomeRole.member,
  );
  Future<void>? gate;

  final List<String> calls = [];

  @override
  Future<List<HomeMember>> members(String homeId) async {
    calls.add('members:$homeId');
    if (gate case final gate?) await gate;
    if (membersFailure case final failure?) throw failure;
    return members_;
  }

  @override
  Future<AcceptedInvitation> acceptInvitation(String token) async {
    calls.add('accept:$token');
    if (gate case final gate?) await gate;
    if (writeFailure case final failure?) throw failure;
    return accepted;
  }

  @override
  Future<void> changeRole(String homeId, String userId, HomeRole role) async {
    calls.add('role:$homeId:$userId:${role.name}');
    if (gate case final gate?) await gate;
    if (writeFailure case final failure?) throw failure;
  }

  @override
  Future<void> rename(String homeId, String name) async {
    calls.add('rename:$homeId:$name');
    if (gate case final gate?) await gate;
    if (writeFailure case final failure?) throw failure;
  }

  @override
  Future<void> moveDevice(String deviceId, String targetHomeId) async {
    calls.add('move:$deviceId:$targetHomeId');
    if (gate case final gate?) await gate;
    if (writeFailure case final failure?) throw failure;
  }

  @override
  Future<void> removeMember(String homeId, String userId) async {
    calls.add('remove:$homeId:$userId');
    if (gate case final gate?) await gate;
    if (writeFailure case final failure?) throw failure;
  }
}

/// The homes a test serves and how often they were read again.
class SpyHomes {
  new(this.initial);

  final HomeContext initial;
  int refreshes = 0;
}

class _SpyNotifier extends HomeContextNotifier {
  new(this._spy);

  final SpyHomes _spy;

  @override
  HomeContext build() => _spy.initial;

  @override
  Future<void> refresh() async {
    _spy.refreshes++;
  }
}

Override spyHomes(SpyHomes spy) =>
    homeContextProvider.overrideWith(() => _SpyNotifier(spy));

/// Two homes, the first one active with [role].
HomeContext twoHomesActive(HomeRole role) {
  final first = HomeSummary(id: homeA, name: 'Dom przy Lipowej', role: role);
  const second = HomeSummary(
    id: 'home-b',
    name: 'Domek letniskowy',
    role: HomeRole.viewer,
  );
  return HomeContext.active(first, [first, second]);
}

/// A gate for requests that are "still in flight".
Completer<void> newGate() => Completer<void>();
