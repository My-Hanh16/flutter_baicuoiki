import 'package:intl/intl.dart';

class CurrencyFormatter {
  static String vnd(num amount) {
    final formatter = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: '₫',
    );
    return formatter.format(amount);
  }
}
