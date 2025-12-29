
import 'package:intl/intl.dart';

class Formatter {
  /// Format angka jadi currency, contoh: 1,234.56
  static String formatNumber(double value) {
    final formatter = NumberFormat("#,##0.00", "en_US");
    return formatter.format(value);
  }

  /// Format angka jadi currency dengan simbol
  /// contoh: Rp 1.234,56 (untuk Indonesia)
  static String formatCurrency(double value, {String locale = "id_ID", String symbol = "Rp"}) {
    final formatter = NumberFormat.currency(
      locale: locale,
      symbol: symbol,
      decimalDigits: 2,
    );
    return formatter.format(value); 
  }
}
