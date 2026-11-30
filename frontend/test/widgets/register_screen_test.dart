import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

import 'package:civic_works_app/screens/register_screen.dart';
import '../test_helpers.dart';

void main() {
  testWidgets('RegisterScreen renders form and validates company toggle', (tester) async {
    await tester.pumpWidget(buildTestApp(const RegisterScreen()));

    expect(find.text('Registro de Usuario'), findsOneWidget);
    // The submit button and lower fields sit below the fold in tests; look
    // past offstage widgets to confirm they are wired up.
    expect(find.text('REGISTRARSE', skipOffstage: false), findsOneWidget);
    expect(find.text('Nombre Completo', skipOffstage: false), findsOneWidget);
    expect(find.text('DNI', skipOffstage: false), findsOneWidget);

    // Switch to company mode -> DNI replaced by CUIT label
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();

    expect(find.text('Nombre de la Empresa', skipOffstage: false), findsOneWidget);
    expect(find.text('CUIT (Empresa)', skipOffstage: false), findsOneWidget);
  });
}
