import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

import 'package:civic_works_app/screens/edit_profile_screen.dart';
import '../test_helpers.dart';

void main() {
  testWidgets('EditProfileScreen renders Citizen fields correctly', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final citizenData = {
      'id': 1,
      'fullName': 'Juan PÃ©rez',
      'email': 'juan@ejemplo.com.ar',
      'role': 'CITIZEN',
      'province': 'Santa Fe',
      'locality': 'Rosario',
      'address': 'San MartÃ­n 1200',
      'dni': '34567890',
      'profession': 'Arquitecto',
    };

    await tester.pumpWidget(buildTestApp(EditProfileScreen(initialData: citizenData)));
    await tester.pumpAndSettle();

    expect(find.text('Datos del Ciudadano'), findsOneWidget);
    expect(find.text('Perfil de Ciudadano Argentino'), findsOneWidget);
    expect(find.text('DNI (Documento Nacional de Identidad) *'), findsOneWidget);
    expect(find.text('ProfesiÃ³n u Oficio'), findsOneWidget);
    expect(find.text('GUARDAR DATOS EN CIVICWORKS'), findsOneWidget);
  });

  testWidgets('EditProfileScreen renders Company fields correctly', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final companyData = {
      'id': 2,
      'fullName': 'Construcciones Rosarinas S.A.',
      'email': 'contacto@construcciones.com.ar',
      'role': 'COMPANY',
      'province': 'Santa Fe',
      'locality': 'Rosario',
      'address': 'Av. Belgrano 450',
      'cuit': '30-70809010-3',
      'taxCategory': 'Responsable Inscripto',
      'industry': 'ConstrucciÃ³n y Obras Civiles',
      'employeeCount': 45,
    };

    await tester.pumpWidget(buildTestApp(EditProfileScreen(initialData: companyData)));
    await tester.pumpAndSettle();

    expect(find.text('Datos de la Empresa'), findsOneWidget);
    expect(find.text('Perfil de Empresa Constructora / Contratista'), findsOneWidget);
    expect(find.text('CUIT de la Empresa (AFIP / ARCA) *'), findsOneWidget);
    expect(find.text('CondiciÃ³n Fiscal ante AFIP/ARCA'), findsOneWidget);
    expect(find.text('Rubro Principal de la Empresa'), findsOneWidget);
    expect(find.text('Cantidad Estimada de Empleados'), findsOneWidget);
  });
}
