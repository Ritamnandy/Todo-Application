import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:client/app/app.dart';
import 'package:client/providers/app_providers.dart';

void main() {
  testWidgets('app root builds with application providers', (
    WidgetTester tester,
  ) async {
    dotenv.loadFromString(envString: 'API_BASE_URL=http://test.local');
    await tester.pumpWidget(applyProviders(child: const MyApp()));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    expect(find.byType(MyApp), findsOneWidget);
  });
}
