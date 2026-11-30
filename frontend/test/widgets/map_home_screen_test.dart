import 'package:flutter_test/flutter_test.dart';

import 'package:civic_works_app/screens/map_home_screen.dart';
import '../test_helpers.dart';

void main() {
  testWidgets('MapHomeScreen renders map and US-010 status filter', (tester) async {
    await tester.pumpWidget(buildTestApp(const MapHomeScreen()));
    // Use pump (not pumpAndSettle) so we don't wait on live tile downloads.
    await tester.pump();

    expect(find.text('Obras en tu Localidad'), findsOneWidget);
    // "Show all" + per-status filter chips (US-010)
    expect(find.text('Todos'), findsOneWidget);
    expect(find.text('PROPOSED'), findsWidgets);
    expect(find.text('IN_PROGRESS'), findsWidgets);
    expect(find.text('COMPLETED'), findsWidgets);

    // Geolocation recenter action is available (US-010)
    expect(find.byTooltip('Centrar en mi ubicación'), findsOneWidget);
  });
}
