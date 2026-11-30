import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:civic_works_app/screens/chat_feed_screen.dart';
import '../test_helpers.dart';

void main() {
  testWidgets('ChatFeedScreen renders without throwing exceptions and shows debate tabs', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      buildTestApp(
        const ChatFeedScreen(),
      ),
    );
    await tester.pump();

    // Verify title and debate elements
    expect(find.text('Debate Ciudadano'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(TabBar), findsOneWidget);
    expect(find.text('Todas las Obras'), findsOneWidget);
  });
}
