import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/environment/presentation/widgets/environment_card.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/test_app.dart';

void main() {
  for (final (name, error, title) in [
    (
      'HOME_REQUIRED',
      const ApiFailure.domain(statusCode: 422, code: 'HOME_REQUIRED'),
      'Nie wiadomo, którego domu dotyczą dane',
    ),
    (
      'HOME_NOT_FOUND',
      const ApiFailure.notFound(code: 'HOME_NOT_FOUND'),
      'Ten dom nie jest już dostępny',
    ),
  ]) {
    testWidgets('$name is a state of its own with a retry', (tester) async {
      var retries = 0;
      await tester.pumpWidget(
        testScreen(
          Scaffold(
            body: EnvironmentFailure(error: error, onRetry: () => retries++),
          ),
        ),
      );

      expect(find.text(title), findsOneWidget);
      await tester.tap(find.text('Spróbuj ponownie'));
      expect(retries, 1);
    });
  }
}
