import 'package:intl/intl.dart';

/// App-wide number/currency formatting helpers.
class Formatters {
  Formatters._();

  static final NumberFormat _amount = NumberFormat('#,##0.00');

  /// Formats a monetary amount with thousands separators and two decimals,
  /// prefixed with the app's "Rs" label, e.g. 49999.6 -> "Rs 49,999.60".
  static String currency(num amount) => 'Rs ${_amount.format(amount)}';
}
