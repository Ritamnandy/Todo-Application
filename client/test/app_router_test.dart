import 'package:flutter_test/flutter_test.dart';
import 'package:client/app/routes/app_router.dart';

void main() {
  group('AppRouter', () {
    test('router is configured', () {
      expect(appRouter, isNotNull);
    });
  });
}
