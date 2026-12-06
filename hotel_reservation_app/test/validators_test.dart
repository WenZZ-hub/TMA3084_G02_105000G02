import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/validators.dart';

void main() {
  group('validateName', () {
    test('returns error when name is empty', () {
      expect(validateName(''), 'Please enter your name');
    });

    test('returns error when name contains only spaces', () {
      expect(validateName('   '), 'Please enter your name');
    });

    test('returns error when name has fewer than 3 characters', () {
      expect(validateName('AB'), 'Name must have at least 3 characters');
    });

    test('returns null when name is valid', () {
      expect(validateName('Wandie'), isNull);
    });
  });

  group('validateEmail', () {
    test('returns error when email is empty', () {
      expect(validateEmail(''), 'Please enter your email');
    });

    test('returns error when email format is invalid', () {
      expect(validateEmail('wandie-email'), 'Enter a valid email address');
    });

    test('returns null when email is valid', () {
      expect(validateEmail('wandie@example.com'), isNull);
    });
  });

  group('validatePhone', () {
    test('returns error when phone number is empty', () {
      expect(validatePhone(''), 'Please enter your phone number');
    });

    test('returns error when phone has fewer than 10 digits', () {
      expect(validatePhone('012345678'), 'Use 10 or 11 digits, numbers only');
    });

    test('returns error when phone contains letters', () {
      expect(validatePhone('012345678A'), 'Use 10 or 11 digits, numbers only');
    });

    test('returns null when phone has 10 digits', () {
      expect(validatePhone('0123456789'), isNull);
    });

    test('returns null when phone has 11 digits', () {
      expect(validatePhone('01234567890'), isNull);
    });
  });

  group('validateCheckIn', () {
    test('returns error when check-in date is null', () {
      expect(validateCheckIn(null), 'Choose a check-in date');
    });

    test('returns null when check-in date is selected', () {
      expect(validateCheckIn(DateTime(2026, 12, 10)), isNull);
    });
  });

  group('validateAgreement', () {
    test('returns error when policy is not accepted', () {
      expect(validateAgreement(false), 'Please accept the hotel policy');
    });

    test('returns null when policy is accepted', () {
      expect(validateAgreement(true), isNull);
    });
  });
}
