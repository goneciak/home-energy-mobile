@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/homes/application/home_management_providers.dart';
import 'package:gi_home/src/features/homes/domain/home_context.dart';
import 'package:gi_home/src/features/homes/presentation/homes_manage_screen.dart';

import '../support/golden.dart';
import '../support/home_access.dart';
import '../support/home_fixtures.dart';
import '../support/home_management_fixtures.dart';

/// "Dom i członkowie": an owner with the members of the home, and a member
/// who may only leave.
void main() {
  late FakeHomeManagement source;

  void manageGoldens(
    String description, {
    required String fileName,
    required HomeRole role,
    bool secondOwner = false,
  }) => screenGoldens(
    description,
    fileName: fileName,
    screen: () => const HomesManageScreen(),
    prepare: (_) async => source = FakeHomeManagement(
      members: sampleMembers(secondOwner: secondOwner),
    ),
    overrides: () => [
      homeManagementSourceProvider.overrideWithValue(source),
      currentUserProvider.overrideWithValue(
        const CurrentUser(
          id: selfId,
          email: 'ola@example.test',
          firstName: 'Ola',
          mustChangePassword: false,
          role: UserRole.user,
        ),
      ),
      homesOverride(
        HomeContext.active(
          HomeSummary(id: homeA, name: sampleHomes.first.name, role: role),
          [
            HomeSummary(id: homeA, name: sampleHomes.first.name, role: role),
            sampleHomes.last,
          ],
        ),
      ),
    ],
  );

  manageGoldens(
    'Home and members: an owner, the only one',
    fileName: 'homes_manage_owner',
    role: HomeRole.owner,
  );

  manageGoldens(
    'Home and members: an owner who may leave',
    fileName: 'homes_manage_owner_leave',
    role: HomeRole.owner,
    secondOwner: true,
  );

  manageGoldens(
    'Home and members: a member',
    fileName: 'homes_manage_member',
    role: HomeRole.member,
  );
}
