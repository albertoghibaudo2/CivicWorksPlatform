import 'package:flutter_test/flutter_test.dart';

import 'package:civic_works_app/services/auth_service.dart';

void main() {
  test('AuthService starts unauthenticated when no secure storage token', () {
    // With no stored token (and storage unavailable in tests), the user is
    // logged out and AuthWrapper falls back to LoginScreen.
    final auth = AuthService();
    expect(auth.isAuthenticated, isFalse);
    expect(auth.currentUser, isNull);
  });
}
