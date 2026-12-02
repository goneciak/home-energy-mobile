import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/lifecycle/app_foreground.dart';
import 'package:gi_home/src/features/devices/application/device_repositories.dart';
import 'package:gi_home/src/features/devices/presentation/device_detail_screen.dart';
import 'package:gi_home/src/features/home/presentation/home_screen.dart';
import 'package:gi_home/src/features/rooms/presentation/device_room_sheet.dart';
import 'package:gi_home/src/features/rooms/presentation/rooms_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_device_source.dart';
import '../../support/fixtures.dart';
import '../../support/room_fixtures.dart';
import '../../support/test_app.dart';

void main() {
  late RoomsCore core;
  late GiCoreClient client;
  const deviceId = '341584fe-d238-44e5-b97b-191ff594bb09';

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
  }

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    UserRole role = UserRole.owner,
    List<Map<String, Object?>>? rooms,
    List<Object> extraOverrides = const [],
    bool listFails = false,
  }) async {
    tester.view
      ..physicalSize = const Size(1200, 3000)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    core = RoomsCore(rooms: rooms)..listFailure = listFails;
    client = (await tester.runAsync(core.client))!;
    addTearDown(client.close);
    await tester.pumpWidget(
      testScreen(
        screen,
        overrides: [...core.overrides(client, role), ...extraOverrides.cast()],
      ),
    );
    await settle(tester);
  }

  Finder key(String value) => find.byKey(ValueKey(value));
  Finder nameField() => key('room-name-field');

  ListTile optionTile(WidgetTester tester, String id) =>
      tester.widget<ListTile>(
        find.descendant(of: key(id), matching: find.byType(ListTile)),
      );

  Future<void> openCreate(WidgetTester tester) async {
    await tester.tap(key('rooms-add'));
    await tester.pumpAndSettle();
  }

  Future<void> tapSave(WidgetTester tester) async {
    await tester.tap(key('room-form-save'));
    await settle(tester);
  }

  Future<void> hold(WidgetTester tester, Future<void> Function() act) async {
    core.hold = Completer<void>();
    await act();
  }

  group('list', () {
    testWidgets('OWNER sees the rooms, the add button and an edit per row', (
      tester,
    ) async {
      await pump(tester, const RoomsScreen());

      expect(find.text('Pomieszczenia'), findsOneWidget);
      expect(find.text('Kotłownia'), findsOneWidget);
      expect(find.text('Salon'), findsOneWidget);
      expect(find.text('Brak opisu'), findsNWidgets(2));
      expect(find.text('Dodaj pomieszczenie'), findsOneWidget);
      expect(find.byTooltip('Edytuj Salon'), findsOneWidget);
      expect(find.byTooltip('Edytuj Kotłownia'), findsOneWidget);
    });

    testWidgets('USER sees the rooms and nothing to change', (tester) async {
      await pump(tester, const RoomsScreen(), role: UserRole.user);

      expect(find.text('Salon'), findsOneWidget);
      expect(key('rooms-add'), findsNothing);
      expect(find.byIcon(Icons.edit_outlined), findsNothing);
      expect(core.writes, isEmpty);
    });

    testWidgets('no rooms: an invitation for OWNER, a note for USER', (
      tester,
    ) async {
      await pump(tester, const RoomsScreen(), rooms: []);
      expect(find.text('Utwórz pierwsze pomieszczenie'), findsOneWidget);
      expect(find.text('Dodaj pomieszczenie'), findsOneWidget);

      await pump(tester, const RoomsScreen(), rooms: [], role: UserRole.user);
      expect(find.text('Utwórz pierwsze pomieszczenie'), findsNothing);
      expect(
        find.text(
          'Nie ma jeszcze żadnych pomieszczeń. Dodaje je właściciel lub '
          'administrator.',
        ),
        findsOneWidget,
      );
      expect(key('rooms-add'), findsNothing);
    });

    testWidgets('a failed load can be retried', (tester) async {
      await pump(tester, const RoomsScreen(), listFails: true);

      expect(find.text('Salon'), findsNothing);
      expect(find.text('Nie udało się wczytać pomieszczeń.'), findsOneWidget);

      core.listFailure = false;
      await tester.tap(find.text('Spróbuj ponownie'));
      await settle(tester);
      expect(find.text('Salon'), findsOneWidget);
    });
  });

  group('create', () {
    testWidgets('an empty name is refused before anything is sent', (
      tester,
    ) async {
      await pump(tester, const RoomsScreen());
      await openCreate(tester);

      await tapSave(tester);

      expect(find.text('Podaj nazwę pomieszczenia'), findsOneWidget);
      expect(core.writes, isEmpty);
    });

    testWidgets('a suggestion fills the name; saving adds the room', (
      tester,
    ) async {
      await pump(tester, const RoomsScreen());
      await openCreate(tester);

      await tester.tap(find.widgetWithText(ActionChip, 'Garaż'));
      await tester.pump();
      expect(tester.widget<TextField>(nameField()).controller!.text, 'Garaż');
      await tapSave(tester);

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Dodano: Garaż'), findsOneWidget);
      expect(find.text('Garaż'), findsOneWidget);
      expect(core.bodyOf('POST /api/v1/rooms'), {'name': 'Garaż'});
    });

    testWidgets('an own name and a description are sent trimmed', (
      tester,
    ) async {
      await pump(tester, const RoomsScreen());
      await openCreate(tester);

      await tester.enterText(nameField(), '  Pracownia ');
      await tester.enterText(key('room-description-field'), ' Na piętrze ');
      await tapSave(tester);

      expect(core.bodyOf('POST /api/v1/rooms'), {
        'name': 'Pracownia',
        'description': 'Na piętrze',
      });
      expect(find.text('Na piętrze'), findsOneWidget);
    });

    testWidgets('a name over 120 characters is refused', (tester) async {
      await pump(tester, const RoomsScreen());
      await openCreate(tester);

      await tester.enterText(nameField(), 'a' * 121);
      await tapSave(tester);

      expect(find.text('Nazwa może mieć najwyżej 120 znaków'), findsOneWidget);
      expect(core.writes, isEmpty);
    });

    testWidgets('a taken name is shown at the field and clears on edit', (
      tester,
    ) async {
      await pump(tester, const RoomsScreen());
      await openCreate(tester);

      await tester.enterText(nameField(), 'Salon');
      await tapSave(tester);

      expect(
        find.text('Pomieszczenie o tej nazwie już istnieje'),
        findsOneWidget,
      );
      expect(find.byType(AlertDialog), findsOneWidget);

      await tester.enterText(nameField(), 'Salon 2');
      await tester.pump();
      expect(
        find.text('Pomieszczenie o tej nazwie już istnieje'),
        findsNothing,
      );
    });

    testWidgets('a rejection and a failure show one message in the form', (
      tester,
    ) async {
      await pump(tester, const RoomsScreen());
      await openCreate(tester);
      await tester.enterText(nameField(), 'Garaż');

      core.writeFailure = (400, 'VALIDATION_FAILED');
      await tapSave(tester);
      expect(key('room-form-error'), findsOneWidget);
      expect(
        find.text('Serwer odrzucił te dane. Sprawdź nazwę i opis.'),
        findsOneWidget,
      );

      core.writeFailure = (403, 'HTTP_403');
      await tapSave(tester);
      expect(key('room-form-error'), findsOneWidget);
      expect(find.byType(AlertDialog), findsOneWidget);
      // Each save sent once; nothing was retried behind the user's back.
      expect(core.count('POST /api/v1/rooms'), 2);
    });

    testWidgets('while the request runs the form cannot be sent twice', (
      tester,
    ) async {
      await pump(tester, const RoomsScreen());
      await openCreate(tester);
      await tester.enterText(nameField(), 'Garaż');

      await hold(tester, () async {
        await tester.tap(key('room-form-save'));
        await tester.pump();
      });
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(
        tester.widget<FilledButton>(key('room-form-save')).onPressed,
        isNull,
      );
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Anuluj'))
            .onPressed,
        isNull,
      );

      core.hold!.complete();
      await settle(tester);
      expect(core.count('POST /api/v1/rooms'), 1);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('cancel closes without a request', (tester) async {
      await pump(tester, const RoomsScreen());
      await openCreate(tester);
      await tester.enterText(nameField(), 'Garaż');

      await tester.tap(find.text('Anuluj'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(core.writes, isEmpty);
    });
  });

  group('rename', () {
    testWidgets('the form starts with the room, saving renames it', (
      tester,
    ) async {
      await pump(tester, const RoomsScreen());
      final salon = core.rooms.firstWhere((r) => r['name'] == 'Salon');

      await tester.tap(find.byTooltip('Edytuj Salon'));
      await tester.pumpAndSettle();
      expect(find.text('Edytuj pomieszczenie'), findsOneWidget);
      // Suggestions are for new rooms only.
      expect(find.byType(ActionChip), findsNothing);
      expect(tester.widget<TextField>(nameField()).controller!.text, 'Salon');

      await tester.enterText(nameField(), 'Pokój dzienny');
      await tapSave(tester);

      expect(find.text('Pomieszczenie zaktualizowane'), findsOneWidget);
      expect(find.text('Pokój dzienny'), findsOneWidget);
      expect(find.text('Salon'), findsNothing);
      expect(core.bodyOf('PATCH /api/v1/rooms/${salon['id']}'), {
        'name': 'Pokój dzienny',
        'description': null,
      });
    });

    testWidgets('a room deleted meanwhile closes the form and refreshes', (
      tester,
    ) async {
      await pump(tester, const RoomsScreen());
      final salon = core.rooms.firstWhere((r) => r['name'] == 'Salon');

      await tester.tap(find.byTooltip('Edytuj Salon'));
      await tester.pumpAndSettle();
      core.rooms.remove(salon);
      core.writeFailure = (404, 'ROOM_NOT_FOUND');
      await tester.enterText(nameField(), 'Nowa');
      await tapSave(tester);

      expect(find.byType(AlertDialog), findsNothing);
      expect(
        find.text('To pomieszczenie już nie istnieje. Odświeżyliśmy listę.'),
        findsOneWidget,
      );
      expect(find.text('Salon'), findsNothing);
    });
  });

  group('device room picker', () {
    Widget host({String? currentRoomId}) => Scaffold(
      body: Center(
        child: Builder(
          builder: (context) => FilledButton(
            onPressed: () => unawaited(
              showDeviceRoomSheet(
                context,
                deviceId: deviceId,
                currentRoomId: currentRoomId,
              ),
            ),
            child: const Text('otwórz'),
          ),
        ),
      ),
    );

    Future<void> open(WidgetTester tester) async {
      await tester.tap(find.text('otwórz'));
      await settle(tester);
    }

    testWidgets('lists "Nieprzypisane" and every room, the current marked', (
      tester,
    ) async {
      await pump(tester, host());
      final salon = core.rooms.firstWhere((r) => r['name'] == 'Salon');
      core.adapter.requests.clear();
      await tester.pumpWidget(
        testScreen(
          host(currentRoomId: salon['id']! as String),
          overrides: core.overrides(client, UserRole.owner),
        ),
      );
      await open(tester);

      expect(find.text('Pomieszczenie urządzenia'), findsOneWidget);
      expect(find.text('Nieprzypisane'), findsOneWidget);
      expect(find.text('Kotłownia'), findsOneWidget);
      expect(find.text('Salon'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(optionTile(tester, 'room-option-${salon['id']}').selected, isTrue);
    });

    testWidgets('picking a room sends only {roomId}, then closes', (
      tester,
    ) async {
      await pump(tester, host());
      await open(tester);
      final salon = core.rooms.firstWhere((r) => r['name'] == 'Salon');

      await tester.tap(key('room-option-${salon['id']}'));
      await settle(tester);

      expect(core.bodyOf('PATCH /api/v1/devices/$deviceId'), {
        'roomId': salon['id'],
      });
      expect(find.text('Pomieszczenie urządzenia'), findsNothing);
      expect(find.text('Zmieniono pomieszczenie urządzenia'), findsOneWidget);
    });

    testWidgets('"Nieprzypisane" sends a null roomId', (tester) async {
      await pump(tester, host());
      final salon = core.rooms.firstWhere((r) => r['name'] == 'Salon');
      await tester.pumpWidget(
        testScreen(
          host(currentRoomId: salon['id']! as String),
          overrides: core.overrides(client, UserRole.owner),
        ),
      );
      await open(tester);

      await tester.tap(key('room-option-none'));
      await settle(tester);

      expect(core.bodyOf('PATCH /api/v1/devices/$deviceId'), {'roomId': null});
    });

    testWidgets('the current room closes the sheet without a request', (
      tester,
    ) async {
      await pump(tester, host());
      await open(tester);

      await tester.tap(key('room-option-none'));
      await settle(tester);

      expect(find.text('Pomieszczenie urządzenia'), findsNothing);
      expect(core.writes, isEmpty);
    });

    testWidgets('a failure leaves the sheet open, nothing changed', (
      tester,
    ) async {
      await pump(tester, host());
      await open(tester);
      core.writeFailure = (500, 'HTTP_500');

      await tester.tap(key('room-option-${core.rooms.first['id']}'));
      await settle(tester);

      expect(key('device-room-error'), findsOneWidget);
      expect(find.text('Pomieszczenie urządzenia'), findsOneWidget);
      expect(
        core.devices.firstWhere((d) => d['id'] == deviceId)['roomId'],
        isNull,
      );
      expect(core.count('PATCH /api/v1/devices/$deviceId'), 1);
    });

    testWidgets('a room that is gone: reload and choose again', (tester) async {
      await pump(tester, host());
      await open(tester);
      final gone = core.rooms.first;
      core.rooms.remove(gone);
      core.writeFailure = (404, 'ROOM_NOT_FOUND');

      await tester.tap(key('room-option-${gone['id']}'));
      await settle(tester);

      expect(find.text('Pomieszczenie urządzenia'), findsOneWidget);
      expect(
        find.text('To pomieszczenie już nie istnieje. Odświeżyliśmy listę.'),
        findsOneWidget,
      );
      expect(key('room-option-${gone['id']}'), findsNothing);
      expect(key('room-option-${core.rooms.first['id']}'), findsOneWidget);
    });

    testWidgets('while the move runs the options are disabled', (tester) async {
      await pump(tester, host());
      await open(tester);

      await hold(tester, () async {
        await tester.tap(key('room-option-${core.rooms.first['id']}'));
        await tester.pump();
      });
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(optionTile(tester, 'room-option-none').onTap, isNull);

      core.hold!.complete();
      await settle(tester);
      expect(core.count('PATCH /api/v1/devices/$deviceId'), 1);
    });
  });

  group('device detail row', () {
    Future<void> pumpDetail(WidgetTester tester, UserRole role) async {
      final source = FakeDeviceSource(
        deviceList: fixtureDevices(),
        roomList: fixtureRooms(),
        details: {fixtureDetail().id: fixtureDetail()},
      );
      await pump(
        tester,
        DeviceDetailScreen(deviceId: fixtureDetail().id),
        role: role,
        extraOverrides: [
          deviceReadSourceProvider.overrideWithValue(source),
          appForegroundProvider.overrideWithValue(AppForeground()),
        ],
      );
    }

    testWidgets('OWNER taps "Pomieszczenie" to open the picker', (
      tester,
    ) async {
      await pumpDetail(tester, UserRole.owner);

      expect(find.text('Nieprzypisane'), findsOneWidget);
      await tester.ensureVisible(key('device-room-row'));
      await tester.tap(key('device-room-row'));
      await tester.pumpAndSettle();

      expect(find.text('Pomieszczenie urządzenia'), findsOneWidget);
      expect(find.text('Salon'), findsOneWidget);
    });

    testWidgets('USER reads the room and cannot change it', (tester) async {
      await pumpDetail(tester, UserRole.user);

      expect(find.text('Pomieszczenie'), findsOneWidget);
      expect(find.text('Nieprzypisane'), findsOneWidget);
      expect(key('device-room-row'), findsNothing);
      expect(core.writes, isEmpty);
    });
  });

  group('home', () {
    Future<void> pumpHome(
      WidgetTester tester,
      UserRole role,
      List<Room> rooms,
    ) async {
      final source = FakeDeviceSource(
        deviceList: fixtureDevices(),
        roomList: rooms,
      );
      await pump(
        tester,
        const HomeScreen(),
        role: role,
        extraOverrides: [
          deviceReadSourceProvider.overrideWithValue(source),
          appForegroundProvider.overrideWithValue(AppForeground()),
        ],
      );
    }

    testWidgets('no rooms: OWNER is offered "Utwórz pomieszczenie"', (
      tester,
    ) async {
      await pumpHome(tester, UserRole.owner, const []);

      expect(key('home-create-room'), findsOneWidget);
      await tester.tap(key('home-create-room'));
      await tester.pumpAndSettle();
      expect(find.text('Utwórz pomieszczenie'), findsWidgets);
      expect(nameField(), findsOneWidget);
    });

    testWidgets('no rooms: USER is not', (tester) async {
      await pumpHome(tester, UserRole.user, const []);
      expect(key('home-create-room'), findsNothing);
    });

    testWidgets('with rooms there is no prompt', (tester) async {
      await pumpHome(tester, UserRole.owner, fixtureRooms());
      expect(key('home-create-room'), findsNothing);
    });
  });
}
