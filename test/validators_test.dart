import 'package:crave_bites/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators.email', () {
    test('rejects empty and malformed emails', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('abc'), isNotNull);
      expect(Validators.email('abc@site'), isNotNull);
    });

    test('accepts a valid email', () {
      expect(Validators.email('ibad@example.com'), isNull);
    });
  });

  group('Validators.password', () {
    test('needs at least 6 characters', () {
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password('123456'), isNull);
    });
  });

  group('Validators.phone', () {
    test('accepts 3XXXXXXXXX and 03XXXXXXXXX', () {
      expect(Validators.phone('3001234567'), isNull);
      expect(Validators.phone('03001234567'), isNull);
    });

    test('rejects wrong numbers', () {
      expect(Validators.phone('12345'), isNotNull);
      expect(Validators.phone('2001234567'), isNotNull);
    });
  });
}
