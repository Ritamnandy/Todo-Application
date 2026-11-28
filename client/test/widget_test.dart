import 'package:flutter_test/flutter_test.dart';
import 'package:client/app/app.dart';

void main() {
  testWidgets('app launches and shows login screen after init', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Splash redirects to login when unauthenticated.
    expect(find.text('Welcome back'), findsOneWidget);
  });
}
