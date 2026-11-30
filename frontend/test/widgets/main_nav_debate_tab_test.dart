import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:civic_works_app/screens/main_nav_screen.dart';
import '../test_helpers.dart';

void main() {
  testWidgets('MainNavScreen switches to Debate tab without error', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      buildTestApp(
        const MainNavScreen(),
      ),
    );
    await tester.pump();

    // Tap on Debate tab (index 2 in bottom nav bar)
    final debateDestination = find.byIcon(Icons.forum_outlined);
    expect(debateDestination, findsOneWidget);

    await tester.tap(debateDestination);
    await tester.pump();

    // Verify debate screen is shown
    expect(find.text('Debate Ciudadano'), findsWidgets);
  });
}
