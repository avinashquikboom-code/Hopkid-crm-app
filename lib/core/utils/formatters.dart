import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static final _currency = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static final _number = NumberFormat.decimalPattern('en_IN');

  static String currency(num? value) => _currency.format(value ?? 0);
  static String number(num? value) => _number.format(value ?? 0);
  static String percent(num? value) => '${(value ?? 0).toStringAsFixed(2)}%';
}
