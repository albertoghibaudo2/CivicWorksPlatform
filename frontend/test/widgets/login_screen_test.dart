import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

import 'package:civic_works_app/screens/login_screen.dart';
import '../test_helpers.dart';

void main() {
  testWidgets('LoginScreen renders credentials form and actions', (tester) async {
    await tester.pumpWidget(buildTestApp(const LoginScreen()));

    // Branding + submit
    expect(find.text('Civic Works'), findsWidgets);
    expect(find.text('INGRESAR'), findsOneWidget);

    // Email and password fields
    expect(find.byType(TextField), findsNWidgets(2));

    // Auth recovery entry points
    expect(find.text('¿Olvidaste tu contraseña?'), findsOneWidget);
    expect(find.text('Verificar Email'), findsOneWidget);
    expect(find.text('Crear Cuenta (Ciudadano o Empresa)'), findsOneWidget);
  });

  testWidgets('LoginScreen toggles to register flow on tap', (tester) async {
    await tester.pumpWidget(buildTestApp(const LoginScreen()));

    await tester.tap(find.text('Crear Cuenta (Ciudadano o Empresa)'));
    await tester.pumpAndSettle();

    // RegisterScreen takes over the route
    expect(find.text('Registro de Usuario'), findsOneWidget);
  });
}
