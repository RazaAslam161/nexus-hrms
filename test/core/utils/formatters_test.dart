import 'package:advanced_hrms_mobile/core/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

void main() {
  setUp(() => Intl.defaultLocale = 'en_US');

  group('Formatters.currency', () {
    test('formats with thousands separators and two decimals', () {
      expect(Formatters.currency(49999.6), 'Rs 49,999.60');
      expect(Formatters.currency(1000000), 'Rs 1,000,000.00');
      expect(Formatters.currency(0), 'Rs 0.00');
    });
  });
}
