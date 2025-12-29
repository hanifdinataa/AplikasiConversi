// lib/models/conversion.dart

class Conversion {
  final String fromCurrency;   // mata uang asal
  final String toCurrency;     // mata uang tujuan
  final double amount;         // jumlah uang yang dikonversi
  final double result;         // hasil konversi

  Conversion({
    required this.fromCurrency,
    required this.toCurrency,
    required this.amount,
    required this.result,
  });
 
  /// Ubah ke Map (untuk simpan ke SharedPreferences / Hive)
  Map<String, dynamic> toMap() {
    return {
      'fromCurrency': fromCurrency,
      'toCurrency': toCurrency,
      'amount': amount,
      'result': result,
    };
  }

  /// Buat objek Conversion dari Map
  factory Conversion.fromMap(Map<String, dynamic> map) {
    return Conversion(
      fromCurrency: map['fromCurrency'],
      toCurrency: map['toCurrency'],
      amount: (map['amount'] as num).toDouble(),
      result: (map['result'] as num).toDouble(),
    );
  }
}
