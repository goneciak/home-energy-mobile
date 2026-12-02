import 'package:test/test.dart';

import '../seed_core.dart';

void main() {
  test('the multi-home seed and the fixtures folder are off by default', () {
    final options = Options.parse(['--init']);

    expect(options.multiHome, isFalse);
    expect(options.fixturesRef, isNull);
  });

  test('--multi-home is read, and only with --init', () {
    expect(Options.parse(['--init', '--multi-home']).multiHome, isTrue);
    expect(() => Options.parse(['--multi-home']), throwsFormatException);
  });

  test('--fixtures-ref names a folder, only with --fixtures', () {
    final options = Options.parse(['--fixtures', '--fixtures-ref', 'abc1234']);

    expect(options.fixturesRef, 'abc1234');
    expect(
      () => Options.parse(['--fixtures-ref', 'abc1234']),
      throwsFormatException,
    );
    for (final path in ['..', '../x', 'a/b', r'a\b', '']) {
      expect(
        () => Options.parse(['--fixtures', '--fixtures-ref', path]),
        throwsFormatException,
        reason: path,
      );
    }
  });
}
