import 'package:flutter_test/flutter_test.dart';
import 'package:civic_works_app/utils/argentina_utils.dart';

void main() {
  group('ArgentinaUtils - CUIT Validation & Formatting', () {
    test('validates correct Argentine CUITs with Modulo 11', () {
      // Real standard test CUITs
      // 20-12345678-? -> 2*5+0*4+1*3+2*2+3*7+4*6+5*5+6*4+7*3+8*2 = 10+0+3+4+21+24+25+24+21+16 = 148; 148%11 = 5; 11-5 = 6 -> 20-12345678-6
      expect(ArgentinaUtils.isValidCuit('20-12345678-6'), isTrue);
      expect(ArgentinaUtils.isValidCuit('20123456786'), isTrue);
      // Company prefix 30
      // 30-70809010-? -> 3*5+0*4+7*3+0*2+8*7+0*6+9*5+0*4+1*3+0*2 = 15+0+21+0+56+0+45+0+3+0 = 140; 140%11 = 8; 11-8 = 3
      expect(ArgentinaUtils.isValidCuit('30-70809010-3'), isTrue);
    });

    test('rejects invalid CUITs', () {
      expect(ArgentinaUtils.isValidCuit(''), isFalse);
      expect(ArgentinaUtils.isValidCuit('12345'), isFalse);
      expect(ArgentinaUtils.isValidCuit('99-12345678-0'), isFalse); // invalid prefix
      expect(ArgentinaUtils.isValidCuit('20-12345678-0'), isFalse); // wrong check digit
    });

    test('formats CUIT with dashes correctly', () {
      expect(ArgentinaUtils.formatCuit('20123456786'), '20-12345678-6');
      expect(ArgentinaUtils.formatCuit('30708090103'), '30-70809010-3');
    });
  });

  group('ArgentinaUtils - DNI Validation & Formatting', () {
    test('validates standard 7 or 8 digit DNIs', () {
      expect(ArgentinaUtils.isValidDni('34567890'), isTrue);
      expect(ArgentinaUtils.isValidDni('8123456'), isTrue);
    });

    test('rejects invalid DNIs', () {
      expect(ArgentinaUtils.isValidDni(''), isFalse);
      expect(ArgentinaUtils.isValidDni('123'), isFalse);
      expect(ArgentinaUtils.isValidDni('1234567890'), isFalse);
      expect(ArgentinaUtils.isValidDni('ABCDEF'), isFalse);
    });

    test('formats DNI with dots correctly', () {
      expect(ArgentinaUtils.formatDni('34567890'), '34.567.890');
      expect(ArgentinaUtils.formatDni('8123456'), '8.123.456');
    });
  });

  group('ArgentinaUtils - Tax Categories & Industries', () {
    test('contains official AFIP/ARCA categories', () {
      expect(ArgentinaUtils.taxCategories, contains('Monotributo'));
      expect(ArgentinaUtils.taxCategories, contains('Responsable Inscripto'));
      expect(ArgentinaUtils.taxCategories, contains('IVA Exento'));
    });

    test('contains civic and public works industries', () {
      expect(ArgentinaUtils.companyIndustries, contains('Construcción y Obras Civiles'));
      expect(ArgentinaUtils.companyIndustries, contains('Infraestructura Vial y Pavimentación'));
    });
  });
}
