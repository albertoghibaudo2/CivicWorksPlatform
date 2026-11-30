import 'package:flutter_test/flutter_test.dart';

import 'package:civic_works_app/screens/feed_screen.dart';
import '../test_helpers.dart';

void main() {
  testWidgets('FeedScreen shows project feed and empty state', (tester) async {
    await tester.pumpWidget(buildTestApp(const FeedScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Feed de Proyectos'), findsOneWidget);
    // No projects loaded in the test provider -> friendly empty state
    expect(find.text('No hay proyectos aún'), findsOneWidget);
  });
}
