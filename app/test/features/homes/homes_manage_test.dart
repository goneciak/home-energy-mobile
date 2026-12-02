import 'dart:async';

import 'package:dio/dio.dart' show ResponseBody;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/widgets/permission_state.dart';
import 'package:gi_home/src/core/widgets/skeleton.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/homes/application/command_guard.dart';
import 'package:gi_home/src/features/homes/application/data_scope.dart';
import 'package:gi_home/src/features/homes/application/home_access_doubts.dart';
import 'package:gi_home/src/features/homes/application/home_management_providers.dart';
import 'package:gi_home/src/features/homes/data/home_management_source.dart';
import 'package:gi_home/src/features/homes/domain/home_context.dart';
import 'package:gi_home/src/features/homes/domain/member_rules.dart';
import 'package:gi_home/src/features/homes/presentation/homes_manage_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_core_adapter.dart';
import '../../support/home_management_fixtures.dart';
import '../../support/test_app.dart';

void main() {
  group('member rules', () {
    test('names, leaving, owners', () {
      final members = sampleMembers();

      expect(MemberRules.displayName(members.first), 'Ola Owner');
      expect(MemberRules.displayName(members[2]), 'jan@example.test');
      expect(MemberRules.mayLeave(HomeRole.owner), isTrue);
      expect(MemberRules.mayLeave(HomeRole.viewer), isTrue);
      expect(MemberRules.mayLeave(HomeRole.service), isFalse);
      expect(MemberRules.mayLeave(HomeRole.unknown), isFalse);
      expect(MemberRules.ownerCount(members), 1);
      expect(MemberRules.isSoleOwner(members, selfId), isTrue);
      expect(MemberRules.isSoleOwner(members, 'anna'), isFalse);
      expect(
        MemberRules.isSoleOwner(sampleMembers(secondOwner: true), selfId),
        isFalse,
      );
      expect(MemberRules.rolesToOffer(members[1]), [
        HomeRole.owner,
        HomeRole.viewer,
      ]);
      expect(MemberRules.rolesToOffer(members.first), [
        HomeRole.member,
        HomeRole.viewer,
      ]);
    });
  });

  group('source and providers', () {
    late FakeCoreAdapter core;
    late GiCoreClient client;

    setUp(() async {
      core = FakeCoreAdapter({
        'POST /api/v1/auth/login': (_) => jsonReply(
          {'accessToken': 'access', 'expiresIn': 900, 'user': ownerUser},
          headers: {
            'set-cookie': [testSetCookie],
          },
        ),
        'GET /api/v1/homes/$homeA/members': (_) => jsonReply([
          {
            'userId': 'u1',
            'role': 'OWNER',
            'email': 'ola@example.test',
            'firstName': 'Ola',
            'lastName': null,
          },
        ]),
        'POST /api/v1/homes/invitations/accept': (_) =>
            jsonReply({'homeId': 'home-b', 'role': 'MEMBER'}),
        'PUT /api/v1/homes/$homeA/members/u2/role': (_) =>
            ResponseBody.fromString('', 204),
        'DELETE /api/v1/homes/$homeA/members/u2': (_) =>
            ResponseBody.fromString('', 204),
      });
      client = GiCoreClient.create(
        address: ApplianceAddress.parse('http://gi-home.local'),
        vault: InMemoryTokenVault(),
        clientInfo: const ClientInfo(appVersion: '0.1.0', platform: 'test'),
        httpClientAdapter: core,
        retryBackoff: (_) => Duration.zero,
      );
      await client.login(email: 'a@gihome.test', password: 'Secret123');
    });

    tearDown(() => client.close());

    test('the source forwards each call to the client', () async {
      final source = GiCoreHomeManagementSource(client);

      expect((await source.members(homeA)).single.email, 'ola@example.test');
      expect((await source.acceptInvitation('t')).homeId, 'home-b');
      await source.changeRole(homeA, 'u2', HomeRole.viewer);
      await source.removeMember(homeA, 'u2');

      expect(core.requests.map((r) => '${r.method} ${r.uri.path}'), [
        'POST /api/v1/auth/login',
        'GET /api/v1/homes/$homeA/members',
        'POST /api/v1/homes/invitations/accept',
        'PUT /api/v1/homes/$homeA/members/u2/role',
        'DELETE /api/v1/homes/$homeA/members/u2',
      ]);
      // The token only travels in the body.
      expect(
        core.requests.every((r) => !r.uri.toString().contains('t=')),
        isTrue,
      );
    });

    test('the provider builds the source of the client', () {
      final container = ProviderContainer(
        retry: (_, _) => null,
        overrides: [giCoreClientProvider.overrideWithValue(client)],
      );
      addTearDown(container.dispose);

      expect(
        container.read(homeManagementSourceProvider),
        isA<GiCoreHomeManagementSource>(),
      );
    });

    test('without a client nothing is sent and the call fails', () async {
      final container = ProviderContainer(
        retry: (_, _) => null,
        overrides: [giCoreClientProvider.overrideWithValue(null)],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(homeManagementSourceProvider).members(homeA),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('actions', () {
    late FakeHomeManagement source;
    late SpyHomes homes;
    late ProviderContainer container;

    setUp(() {
      source = FakeHomeManagement();
      homes = SpyHomes(twoHomesActive(HomeRole.owner));
      container = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          homeManagementSourceProvider.overrideWithValue(source),
          spyHomes(homes),
        ],
      );
      addTearDown(container.dispose);
    });

    test('accepting joins and reads the homes again', () async {
      final result = await container
          .read(homeManagementProvider)
          .acceptInvitation('tok');

      expect(result.failure, isNull);
      expect(result.accepted?.homeId, 'home-b');
      expect(source.calls, ['accept:tok']);
      expect(homes.refreshes, 1);
    });

    test('a refused invitation is the failure, nothing else changes', () async {
      source.writeFailure = const ApiFailure.notFound(code: 'INVITE_INVALID');

      final result = await container
          .read(homeManagementProvider)
          .acceptInvitation('tok');

      expect(result.accepted, isNull);
      expect(result.failure?.code, 'INVITE_INVALID');
      expect(homes.refreshes, 0);
    });

    test('a role change succeeds or answers its failure', () async {
      final actions = container.read(homeManagementProvider);

      expect(await actions.changeRole(homeA, 'anna', HomeRole.viewer), isNull);
      // The user's own role may have changed: the homes are read again.
      expect(homes.refreshes, 1);
      source.writeFailure = const ApiFailure.domain(
        statusCode: 409,
        code: 'LAST_OWNER',
      );
      final failure = await actions.changeRole(homeA, 'anna', HomeRole.member);

      expect(failure?.code, 'LAST_OWNER');
      expect(source.calls, [
        'role:$homeA:anna:viewer',
        'role:$homeA:anna:member',
      ]);
      expect(homes.refreshes, 1);
    });

    test('removing someone does not read the homes, leaving does', () async {
      final actions = container.read(homeManagementProvider);

      expect(await actions.removeMember(homeA, 'jan', leaving: false), isNull);
      expect(homes.refreshes, 0);
      expect(await actions.removeMember(homeA, selfId, leaving: true), isNull);
      expect(homes.refreshes, 1);
      source.writeFailure = const ApiFailure.unreachable();
      expect(
        await actions.removeMember(homeA, 'jan', leaving: true),
        isA<UnreachableFailure>(),
      );
      expect(homes.refreshes, 1);
    });

    test('a refusal about the home is a doubt about the access', () async {
      source.writeFailure = const ApiFailure.forbidden(code: 'HOME_FORBIDDEN');

      await container
          .read(homeManagementProvider)
          .changeRole(homeA, 'anna', HomeRole.viewer);

      expect(container.read(homeAccessDoubtsProvider)?.code, 'HOME_FORBIDDEN');
    });

    test('the home is not switched while a write is in flight', () async {
      final gate = Completer<void>();
      source.gate = gate.future;
      final write = container
          .read(homeManagementProvider)
          .changeRole(homeA, 'anna', HomeRole.viewer);
      await Future<void>.delayed(Duration.zero);

      expect(container.read(commandGuardProvider).pending, 1);
      gate.complete();
      await write;
      expect(container.read(commandGuardProvider).pending, 0);
    });

    test('the members are read for the home and refused as sent', () async {
      expect(
        (await container.read(homeMembersProvider(homeA).future)).length,
        3,
      );

      source.membersFailure = const ApiFailure.forbidden(
        code: 'HOME_FORBIDDEN',
      );
      container.invalidate(homeMembersProvider(homeA));
      await expectLater(
        container.read(homeMembersProvider(homeA).future),
        throwsA(isA<ForbiddenFailure>()),
      );
      expect(container.read(homeAccessDoubtsProvider)?.code, 'HOME_FORBIDDEN');
    });

    test('nothing is asked before the home is known', () async {
      final waiting = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          homeManagementSourceProvider.overrideWithValue(source),
          dataScopeProvider.overrideWithValue(const DataScope(ready: false)),
        ],
      );
      addTearDown(waiting.dispose);
      var done = false;
      unawaited(
        waiting
            .read(homeMembersProvider(homeA).future)
            .then((_) => done = true),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(done, isFalse);
      expect(source.calls, isEmpty);
    });

    test('a failed home read is the failure of the members', () async {
      final broken = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          homeManagementSourceProvider.overrideWithValue(source),
          dataScopeProvider.overrideWithValue(
            const DataScope(ready: false, failure: ApiFailure.unreachable()),
          ),
        ],
      );
      addTearDown(broken.dispose);
      broken.listen(homeMembersProvider(homeA), (_, _) {}, onError: (_, _) {});

      await expectLater(
        broken.read(homeMembersProvider(homeA).future),
        throwsA(isA<UnreachableFailure>()),
      );
      expect(source.calls, isEmpty);
    });
  });

  group('screen', () {
    late FakeHomeManagement source;
    late SpyHomes homes;

    setUp(() {
      source = FakeHomeManagement();
    });

    Future<void> pump(
      WidgetTester tester, {
      HomeContext? context,
      HomeRole role = HomeRole.owner,
      Size size = const Size(400, 2400),
      double textScale = 1,
      List<Override> overrides = const [],
    }) async {
      homes = SpyHomes(context ?? twoHomesActive(role));
      tester.view
        ..physicalSize = size * 3
        ..devicePixelRatio = 3;
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        testScreen(
          const HomesManageScreen(),
          overrides: [
            homeManagementSourceProvider.overrideWithValue(source),
            spyHomes(homes),
            currentUserProvider.overrideWithValue(
              const CurrentUser(
                id: selfId,
                email: 'ola@example.test',
                firstName: 'Ola',
                mustChangePassword: false,
                role: UserRole.user,
              ),
            ),
            ...overrides,
          ],
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    Future<void> openMenu(WidgetTester tester, String userId) async {
      await tester.tap(find.byKey(ValueKey('member-menu-$userId')));
      await tester.pumpAndSettle();
    }

    Future<void> choose(WidgetTester tester, String key) async {
      await tester.tap(find.byKey(ValueKey(key)));
      await tester.pumpAndSettle();
    }

    testWidgets('an owner sees the homes and the members', (tester) async {
      await pump(tester);

      expect(find.widgetWithText(AppBar, 'Dom i członkowie'), findsOneWidget);
      expect(find.text('Twoje domy'), findsOneWidget);
      expect(
        find.text('Twoja rola: Właściciel domu · Bieżący dom'),
        findsOneWidget,
      );
      expect(find.text('Twoja rola: Tylko podgląd'), findsOneWidget);
      expect(find.text('Członkowie: Dom przy Lipowej'), findsOneWidget);
      expect(find.text('Ola Owner (Ty)'), findsOneWidget);
      expect(find.text('Anna Kowalska'), findsOneWidget);
      expect(find.text('anna@example.test · Domownik'), findsOneWidget);
      expect(find.text('jan@example.test'), findsOneWidget);
      expect(source.calls, ['members:$homeA']);
      expect(
        find.byKey(const ValueKey('members-invite-unavailable')),
        findsOneWidget,
      );
      // Nobody manages themselves from the list.
      expect(find.byKey(const ValueKey('member-menu-$selfId')), findsNothing);
      expect(find.byKey(const ValueKey('member-menu-anna')), findsOneWidget);
    });

    testWidgets('the only owner cannot leave and is told why', (tester) async {
      await pump(tester);

      final leave = tester.widget<ListTile>(
        find.byKey(const ValueKey('leave-home')),
      );
      expect(leave.enabled, isFalse);
      expect(
        find.text(
          'Jesteś jedynym właścicielem. Najpierw nadaj rolę właściciela '
          'komuś innemu.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('an owner changes a role and is told so', (tester) async {
      await pump(tester);

      await openMenu(tester, 'anna');
      expect(find.text('Zmień rolę na: Właściciel domu'), findsOneWidget);
      expect(find.text('Zmień rolę na: Tylko podgląd'), findsOneWidget);
      expect(find.text('Zmień rolę na: Domownik'), findsNothing);
      await choose(tester, 'member-role-viewer');

      expect(source.calls, contains('role:$homeA:anna:viewer'));
      expect(find.text('Rola zmieniona.'), findsOneWidget);
      // The list is read again.
      expect(source.calls.where((c) => c.startsWith('members')), hasLength(2));
    });

    testWidgets('making an owner asks first', (tester) async {
      await pump(tester);

      await openMenu(tester, 'anna');
      await choose(tester, 'member-role-owner');
      expect(find.text('Nadać rolę właściciela: Anna Kowalska?'), findsOne);
      await choose(tester, 'confirm-cancel');
      expect(source.calls, ['members:$homeA']);

      await openMenu(tester, 'anna');
      await choose(tester, 'member-role-owner');
      await choose(tester, 'confirm-ok');
      expect(source.calls, contains('role:$homeA:anna:owner'));
    });

    testWidgets('removing a member asks first', (tester) async {
      await pump(tester);

      await openMenu(tester, 'jan');
      await choose(tester, 'member-remove');
      expect(find.text('Usunąć: jan@example.test?'), findsOneWidget);
      await choose(tester, 'confirm-cancel');
      expect(source.calls, ['members:$homeA']);

      await openMenu(tester, 'jan');
      await choose(tester, 'member-remove');
      await choose(tester, 'confirm-ok');
      expect(source.calls, contains('remove:$homeA:jan'));
      expect(find.text('Członek usunięty z domu.'), findsOneWidget);
    });

    testWidgets('GI Core refusing the last owner is explained', (tester) async {
      await pump(tester);
      source.writeFailure = const ApiFailure.domain(
        statusCode: 409,
        code: 'LAST_OWNER',
      );

      await openMenu(tester, 'anna');
      await choose(tester, 'member-role-viewer');

      expect(
        find.text(
          'Dom musi mieć co najmniej jednego właściciela. Najpierw nadaj '
          'rolę właściciela komuś innemu.',
        ),
        findsOneWidget,
      );
      expect(find.text('Rola zmieniona.'), findsNothing);
    });

    testWidgets('another failure is worded generally', (tester) async {
      await pump(tester);
      source.writeFailure = const ApiFailure.unreachable();

      await openMenu(tester, 'anna');
      await choose(tester, 'member-role-viewer');

      expect(find.textContaining('Nie można połączyć się'), findsOneWidget);
    });

    testWidgets('with a second owner the owner may leave', (tester) async {
      source.members_ = sampleMembers(secondOwner: true);
      await pump(tester);

      final leave = tester.widget<ListTile>(
        find.byKey(const ValueKey('leave-home')),
      );
      expect(leave.enabled, isTrue);
      await tester.tap(find.byKey(const ValueKey('leave-home')));
      await tester.pumpAndSettle();
      expect(find.text('Opuścić dom: Dom przy Lipowej?'), findsOneWidget);
      await choose(tester, 'confirm-cancel');
      expect(source.calls, ['members:$homeA']);

      await tester.tap(find.byKey(const ValueKey('leave-home')));
      await tester.pumpAndSettle();
      await choose(tester, 'confirm-ok');

      expect(source.calls, contains('remove:$homeA:$selfId'));
      expect(find.text('Opuszczono dom.'), findsOneWidget);
      expect(homes.refreshes, 1);
    });

    for (final role in [HomeRole.member, HomeRole.viewer]) {
      testWidgets('a ${role.name} cannot read the members but may leave', (
        tester,
      ) async {
        await pump(tester, role: role);

        expect(
          find.byKey(const ValueKey('members-owner-only')),
          findsOneWidget,
        );
        expect(
          find.text(
            'Członków domu Dom przy Lipowej widzi i zmienia tylko jego '
            'właściciel.',
          ),
          findsOneWidget,
        );
        expect(source.calls, isEmpty);
        expect(find.byKey(const ValueKey('member-menu-anna')), findsNothing);
        final leave = tester.widget<ListTile>(
          find.byKey(const ValueKey('leave-home')),
        );
        expect(leave.enabled, isTrue);

        await tester.tap(find.byKey(const ValueKey('leave-home')));
        await tester.pumpAndSettle();
        await choose(tester, 'confirm-ok');
        expect(source.calls, ['remove:$homeA:$selfId']);
      });
    }

    testWidgets('temporary service access cannot be left', (tester) async {
      await pump(tester, role: HomeRole.service);

      expect(find.byKey(const ValueKey('members-owner-only')), findsOneWidget);
      expect(find.byKey(const ValueKey('leave-home')), findsNothing);
    });

    testWidgets('members still loading show a skeleton', (tester) async {
      final gate = Completer<void>();
      source.gate = gate.future;
      await pump(tester);

      expect(find.byType(Skeleton), findsOneWidget);
      gate.complete();
      await tester.pump();
      await tester.pump();
      expect(find.text('Anna Kowalska'), findsOneWidget);
    });

    testWidgets('members that cannot be read can be retried', (tester) async {
      source.membersFailure = const ApiFailure.unreachable();
      await pump(tester);

      expect(find.byType(FilledButton), findsOneWidget);
      source.membersFailure = null;
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      await tester.pump();
      expect(find.text('Anna Kowalska'), findsOneWidget);
    });

    testWidgets('a refusal of the list is a refusal, with no retry', (
      tester,
    ) async {
      source.membersFailure = const ApiFailure.forbidden(
        code: 'HOME_FORBIDDEN',
      );
      await pump(tester);

      expect(find.byType(PermissionState), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
    });

    testWidgets('while one change runs the others wait', (tester) async {
      await pump(tester);
      final gate = Completer<void>();
      source.gate = gate.future;

      await openMenu(tester, 'anna');
      await tester.tap(find.byKey(const ValueKey('member-role-viewer')));
      await tester.pump();
      await tester.pump();

      final button = tester.widget<PopupMenuButton<Object>>(
        find.byKey(const ValueKey('member-menu-jan')),
      );
      expect(button.enabled, isFalse);
      gate.complete();
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<PopupMenuButton<Object>>(
              find.byKey(const ValueKey('member-menu-jan')),
            )
            .enabled,
        isTrue,
      );
    });

    testWidgets('without an active home only joining is offered', (
      tester,
    ) async {
      await pump(tester, context: const HomeContext.noHome());

      expect(find.text('Twoje domy'), findsNothing);
      expect(find.byKey(const ValueKey('leave-home')), findsNothing);
      expect(find.byKey(const ValueKey('accept-invitation')), findsOneWidget);
      expect(source.calls, isEmpty);
    });

    group('accepting an invitation', () {
      Future<void> open(WidgetTester tester) async {
        await tester.ensureVisible(
          find.byKey(const ValueKey('accept-invitation')),
        );
        await tester.tap(find.byKey(const ValueKey('accept-invitation')));
        await tester.pumpAndSettle();
      }

      testWidgets('the token field does not learn the token', (tester) async {
        await pump(tester);
        await open(tester);

        final field = tester.widget<TextField>(
          find.byKey(const ValueKey('invite-token')),
        );
        expect(field.enableSuggestions, isFalse);
        expect(field.autocorrect, isFalse);
        expect(field.enableIMEPersonalizedLearning, isFalse);
        expect(field.autofillHints, anyOf(isNull, isEmpty));
        final join = tester.widget<FilledButton>(
          find.byKey(const ValueKey('invite-join')),
        );
        expect(join.onPressed, isNull);
      });

      testWidgets('a token joins the home and the role is told', (
        tester,
      ) async {
        await pump(tester);
        await open(tester);

        await tester.enterText(
          find.byKey(const ValueKey('invite-token')),
          '  tok-123  ',
        );
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('invite-join')));
        await tester.pumpAndSettle();

        expect(source.calls.last, 'accept:tok-123');
        expect(find.byKey(const ValueKey('invite-token')), findsNothing);
        expect(
          find.text('Dołączono do domu. Twoja rola: Domownik.'),
          findsOneWidget,
        );
        expect(homes.refreshes, 1);
      });

      testWidgets('the keyboard action joins as well', (tester) async {
        await pump(tester);
        await open(tester);

        await tester.enterText(find.byKey(const ValueKey('invite-token')), 'x');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();

        expect(source.calls.last, 'accept:x');
      });

      testWidgets('an empty field does not join with the keyboard', (
        tester,
      ) async {
        await pump(tester);
        await open(tester);

        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();

        expect(source.calls.where((c) => c.startsWith('accept')), isEmpty);
      });

      testWidgets('an invalid invitation says so and stays open', (
        tester,
      ) async {
        source.writeFailure = const ApiFailure.notFound(code: 'INVITE_INVALID');
        await pump(tester);
        await open(tester);

        await tester.enterText(
          find.byKey(const ValueKey('invite-token')),
          'bad',
        );
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('invite-join')));
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Zaproszenie jest nieprawidłowe, wygasło albo zostało wysłane '
            'na inne konto.',
          ),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('invite-token')), findsOneWidget);
        // The token is not part of the message.
        expect(
          tester.widget<Text>(find.byKey(const ValueKey('invite-error'))).data,
          isNot(contains('bad')),
        );
        expect(homes.refreshes, 0);
      });

      testWidgets('another failure is worded generally', (tester) async {
        source.writeFailure = const ApiFailure.timeout();
        await pump(tester);
        await open(tester);

        await tester.enterText(find.byKey(const ValueKey('invite-token')), 'a');
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('invite-join')));
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('invite-error')), findsOneWidget);
      });

      testWidgets('while joining nothing else can be pressed', (tester) async {
        final gate = Completer<void>();
        await pump(tester);
        await open(tester);
        source.gate = gate.future;

        await tester.enterText(find.byKey(const ValueKey('invite-token')), 'a');
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('invite-join')));
        await tester.pump();

        expect(
          tester
              .widget<FilledButton>(find.byKey(const ValueKey('invite-join')))
              .onPressed,
          isNull,
        );
        expect(
          tester
              .widget<TextButton>(find.byKey(const ValueKey('invite-cancel')))
              .onPressed,
          isNull,
        );
        gate.complete();
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('invite-token')), findsNothing);
      });

      testWidgets('cancelling joins nothing', (tester) async {
        await pump(tester);
        await open(tester);

        await tester.tap(find.byKey(const ValueKey('invite-cancel')));
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('invite-token')), findsNothing);
        expect(source.calls.where((c) => c.startsWith('accept')), isEmpty);
      });
    });

    for (final (name, size) in [
      ('small phone', const Size(320, 568)),
      ('tablet landscape', const Size(840, 600)),
    ]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('$name at text x$scale has no overflow', (tester) async {
          source.members_ = sampleMembers(secondOwner: true);
          await pump(tester, size: size, textScale: scale);
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          await tester.scrollUntilVisible(
            find.byKey(const ValueKey('accept-invitation')),
            300,
            scrollable: find.byType(Scrollable).first,
            maxScrolls: 100,
          );
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('the accept dialog fits a small phone at text x2', (
      tester,
    ) async {
      await pump(tester, size: const Size(320, 568), textScale: 2);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('accept-invitation')),
        300,
        scrollable: find.byType(Scrollable).first,
        maxScrolls: 100,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('accept-invitation')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('accept-invitation')));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('invite-token')), findsOneWidget);
    });
  });
}
