import 'package:intl/intl.dart';

class PembantuMataUang {
  static String format(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  static String formatWithDecimals(double amount, {int decimals = 2}) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: decimals,
    );
    return formatter.format(amount);
  }
}

typedef CurrencyHelper = PembantuMataUang;
