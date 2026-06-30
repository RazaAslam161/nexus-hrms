import 'package:advanced_hrms_mobile/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators.requiredAmount', () {
    test('rejects empty / null', () {
      expect(Validators.requiredAmount(''), 'Required');
      expect(Validators.requiredAmount('   '), 'Required');
      expect(Validators.requiredAmount(null), 'Required');
    });
    test('rejects non-numeric', () {
      expect(Validators.requiredAmount('abc'), 'Enter a valid number');
      expect(Validators.requiredAmount('50,000'), 'Enter a valid number');
    });
    test('rejects negative', () {
      expect(Validators.requiredAmount('-5'), 'Cannot be negative');
    });
    test('accepts valid non-negative numbers', () {
      expect(Validators.requiredAmount('100'), isNull);
      expect(Validators.requiredAmount('99.99'), isNull);
      expect(Validators.requiredAmount('0'), isNull);
    });
  });

  group('Validators.optionalAmount', () {
    test('treats empty as valid (zero)', () {
      expect(Validators.optionalAmount(''), isNull);
      expect(Validators.optionalAmount(null), isNull);
    });
    test('still rejects bad input', () {
      expect(Validators.optionalAmount('x'), 'Enter a valid number');
      expect(Validators.optionalAmount('-1'), 'Cannot be negative');
    });
    test('accepts valid', () {
      expect(Validators.optionalAmount('5'), isNull);
    });
  });
}
