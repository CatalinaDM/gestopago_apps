import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'es_MX',
    symbol: '\$',
    decimalDigits: 2,
  );

  static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy HH:mm', 'es_MX');

  static String formatMoney(double? amount) {
    if (amount == null) return '\$0.00';
    return _currencyFormat.format(amount);
  }

  static String formatDate(DateTime? date) {
    if (date == null) return '';
    try {
      return _dateFormat.format(date);
    } catch (_) {
      return date.toString().split('.')[0];
    }
  }
}

