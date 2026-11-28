import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:client/core/storage/secure_storage.dart';
import 'package:client/features/auth/providers/auth_provider.dart';
import 'package:client/features/profile/screens/profile_screen.dart';

import 'fakes/fake_auth_service.dart';

void main() {
  testWidgets('profile screen shows account details and actions', (
    tester,
  ) async {
    final storage = SecureStorage(InMemorySecureStorageBackend());
    final auth = AuthProvider(
      authService: FakeAuthService(secureStorage: storage),
      secureStorage: storage,
    );
    await auth.login(email: 'test@example.com', password: 'password');

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: auth,
        child: const MaterialApp(home: ProfileScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Test User'), findsOneWidget);
    expect(find.text('test@example.com'), findsOneWidget);
    expect(find.text('Account settings'), findsOneWidget);
    expect(find.text('Edit profile'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
  });
}
