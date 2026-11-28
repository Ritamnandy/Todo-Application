import 'package:flutter_test/flutter_test.dart';
import 'package:client/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('email accepts valid addresses', () {
      expect(Validators.email('test@example.com'), isNull);
      expect(Validators.email('user.name+tag@domain.co.uk'), isNull);
    });

    test('email rejects invalid input', () {
      expect(Validators.email(null), 'Email is required');
      expect(Validators.email(''), 'Email is required');
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email('a@b'), isNotNull);
    });

    test('password enforces minimum length', () {
      expect(Validators.password('short'), isNotNull);
      expect(Validators.password('password123'), isNull);
      expect(Validators.password(null), 'Password is required');
    });

    test('confirmPassword matches', () {
      expect(Validators.confirmPassword('abc', 'abc'), isNull);
      expect(
        Validators.confirmPassword('abc', 'abd'),
        'Passwords do not match',
      );
      expect(
        Validators.confirmPassword(null, 'abc'),
        'Please confirm your password',
      );
    });

    test('fullName requires at least 2 chars', () {
      expect(Validators.fullName('A'), isNotNull);
      expect(Validators.fullName('John Doe'), isNull);
      expect(Validators.fullName(null), 'Full name is required');
    });

    test('required rejects empty', () {
      expect(Validators.required(null), 'This field is required');
      expect(Validators.required(''), 'This field is required');
      expect(Validators.required('x'), isNull);
      expect(Validators.required('x', field: 'Title'), 'Title is required');
    });
  });
}
