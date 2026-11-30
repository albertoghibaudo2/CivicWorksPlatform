import 'package:flutter_test/flutter_test.dart';
import 'package:civic_works_app/models/user_model.dart';

void main() {
  test('User.fromJson maps walletBalance and role', () {
    final u = User.fromJson({
      'id': 1,
      'email': 'ana@civic.com',
      'fullName': 'Ana López',
      'country': 'Argentina',
      'province': 'Santa Fe',
      'locality': 'Rosario',
      'address': 'Calle 1',
      'role': 'COMPANY',
      'walletBalance': 500.0,
    });

    expect(u.wallet, 500.0); // US-009: funding debits this balance
    expect(u.isCompany, isTrue);
  });

  test('User.isCompany is false for citizens by default', () {
    final c = User.fromJson({
      'id': 2,
      'email': 'cit@civic.com',
      'fullName': 'Citizen',
      'country': 'Argentina',
      'province': '',
      'locality': '',
      'address': '',
    });
    expect(c.role, 'CITIZEN');
    expect(c.isCompany, isFalse);
    expect(c.wallet, 0.0);
  });
}
