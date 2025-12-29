// lib/services/storage_service.dart

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/conversion.dart';

class StorageService {
  static const String _favoritesKey = "favorites";
  static const String _historyKey = "history";

  /// Simpan konversi ke history (max 10)
  Future<void> saveHistory(Conversion conversion) async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getStringList(_historyKey) ?? [];
 
    // Tambah data terbaru ke depan
    historyJson.insert(0, jsonEncode(conversion.toMap()));

    // Batasi max 10 item
    if (historyJson.length > 10) {
      historyJson.removeLast();
    }

    await prefs.setStringList(_historyKey, historyJson);
  }

  /// Ambil history
  Future<List<Conversion>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getStringList(_historyKey) ?? [];
    return historyJson
        .map((item) => Conversion.fromMap(jsonDecode(item)))
        .toList();
  }

  /// Simpan favorit
  Future<void> addFavorite(Conversion conversion) async {
    final prefs = await SharedPreferences.getInstance();
    final favJson = prefs.getStringList(_favoritesKey) ?? [];

    // Cegah duplikat (cek kombinasi from → to)
    final exists = favJson.any((item) {
      final map = jsonDecode(item);
      return map['fromCurrency'] == conversion.fromCurrency &&
          map['toCurrency'] == conversion.toCurrency;
    });

    if (!exists) {
      favJson.add(jsonEncode(conversion.toMap()));
      await prefs.setStringList(_favoritesKey, favJson);
    }
  }

  /// Ambil favorit
  Future<List<Conversion>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favJson = prefs.getStringList(_favoritesKey) ?? [];
    return favJson
        .map((item) => Conversion.fromMap(jsonDecode(item)))
        .toList();
  }

  /// Hapus favorit
  Future<void> removeFavorite(String fromCurrency, String toCurrency) async {
    final prefs = await SharedPreferences.getInstance();
    final favJson = prefs.getStringList(_favoritesKey) ?? [];

    favJson.removeWhere((item) {
      final map = jsonDecode(item);
      return map['fromCurrency'] == fromCurrency &&
          map['toCurrency'] == toCurrency;
    });

    await prefs.setStringList(_favoritesKey, favJson);
  }
}
