import 'package:flutter_test/flutter_test.dart';
import 'package:gi_home/src/features/rooms/domain/room_form.dart';

void main() {
  group('room name', () {
    test('is trimmed before it is judged', () {
      expect(RoomForm.checkName('  Salon  '), isNull);
      expect(RoomForm.checkName('   '), RoomNameProblem.empty);
      expect(RoomForm.checkName(''), RoomNameProblem.empty);
    });

    test('may have 120 characters, not 121', () {
      expect(RoomForm.checkName('a' * 120), isNull);
      expect(RoomForm.checkName('a' * 121), RoomNameProblem.tooLong);
      // The spaces around do not count: the server trims too.
      expect(RoomForm.checkName('  ${'a' * 120}  '), isNull);
    });
  });

  group('room description', () {
    test('is optional and trimmed', () {
      expect(RoomForm.checkDescription(''), isNull);
      expect(RoomForm.checkDescription('   '), isNull);
    });

    test('may have 500 characters, not 501', () {
      expect(RoomForm.checkDescription('a' * 500), isNull);
      expect(
        RoomForm.checkDescription('a' * 501),
        RoomDescriptionProblem.tooLong,
      );
    });
  });
}
