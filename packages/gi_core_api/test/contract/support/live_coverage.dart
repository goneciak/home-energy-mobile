import 'package:gi_core_api/gi_core_api.dart';

/// Catalog entries that legitimately have no live contract test, each with
/// the reason (plan §6.2, §17.2: "every entry has a fixture test and a live
/// contract test"). `test/catalog_coverage_test.dart` fails for an entry that
/// is neither covered by a `liveCoverage` list of a `*_contract_test.dart`
/// file nor listed here, and for a stale entry here that is covered after
/// all. `tools/gen_backend_contract.dart` prints the reasons in
/// `docs/backend-contract.md`.
///
/// Add an entry here (with its reason) only for an endpoint the contract
/// stack cannot or must not reach.
const liveCoverageExemptions = <Endpoint, String>{
  GiEndpoints.weatherRefresh:
      'Makes GI Core call the external weather provider, which contract tests '
      'must not do; covered by unit tests on a hand-written fixture and by '
      'tools/mock_core.',
  GiEndpoints.boilerConfig:
      'The contract stacks seed no GI Boiler device and the route is absent '
      'on the pinned backend; covered by unit tests on a hand-written fixture '
      'and by tools/mock_core.',
  GiEndpoints.deviceEvents:
      'The contract stacks record no device events and the route is absent '
      'on the pinned backend; covered by unit tests on a hand-written '
      'fixture and by tools/mock_core.',
  GiEndpoints.homeMembers:
      'Needs a home with members on the newer backend; covered by unit tests '
      'on a hand-written fixture and by tools/mock_core.',
  GiEndpoints.invitationAccept:
      'Needs an invitation token, whose delivery is not part of the contract '
      '(BL-6); covered by unit tests and by tools/mock_core.',
  GiEndpoints.memberRoleChange:
      'Changes memberships of the seeded homes, which the shared contract '
      'stack must keep; covered by unit tests and by tools/mock_core.',
  GiEndpoints.memberRemove:
      'Changes memberships of the seeded homes, which the shared contract '
      'stack must keep; covered by unit tests and by tools/mock_core.',
};
