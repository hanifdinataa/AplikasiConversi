import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;

import 'favorites_screen.dart';

class HomeScreen extends StatefulWidget { 
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _amountController = TextEditingController();
  final String _apiKey = "077d0559586a8d521b011140"; 
  
  String _fromCurrency = "USD";
  String _toCurrency = "IDR";
  double? _result;
  Map<String, dynamic> _rates = {};
  bool _isLoading = true;

  final List<String> _currencies = [
    "USD", "EUR", "JPY", "GBP", "AUD", "CAD", "CHF", "CNY", "HKD", "NZD",
    "SEK", "KRW", "SGD", "NOK", "MXN", "INR", "RUB", "ZAR", "TRY", "BRL",
    "TWD", "DKK", "PLN", "THB", "IDR", "HUF", "CZK", "ILS", "CLP", "PHP",
    "AED", "COP", "SAR", "MYR", "RON", "ARS", "PKR", "QAR", "KWD", "NGN",
    "BDT", "VND", "EGP", "MAD", "UAH", "KES", "OMR", "LKR", "BHD", "GHS",
    "XOF", "XAF", "ETB", "TZS", "UGX", "NPR", "BND", "MUR", "BWP", "MZN",
    "AOA", "DZD", "LBP", "JOD", "IRR", "IQD", "MMK", "KZT", "UZS", "GEL",
    "AZN", "BYN", "ALL", "MKD", "BAM", "MDL", "ISK", "HRK", "RSD", "BGN",
    "SRD", "PYG", "UYU", "BOB", "NAD", "SDG", "SYP", "AFN", "MNT", "KYD",
    "FJD", "XPF", "WST", "TOP", "PGK", "BTN", "LAK", "KHR", "BZD", "HTG",
    "JMD", "TTD", "XCD", "BSD", "ANG", "AWG", "CUP", "DOP", "GTQ", "HNL",
    "NIO", "PAB", "CRC", "PEN", "VES", "GNF", "CDF", "MWK", "ZMW", "SZL",
    "LSL", "RWF", "BIF", "SOS", "DJF", "MGA", "SCR", "SLL", "MRU", "LYD",
    "TND", "YER", "MVR", "KGS", "TJS", "ERN", "XDR", "XAU", "XAG", "XPT", "XPD"
  ];

  @override
  void initState() {
    super.initState();
    _fetchRates();
  }

  Future<void> _fetchRates() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.get(Uri.parse(
          'https://v6.exchangerate-api.com/v6/$_apiKey/latest/$_fromCurrency'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _rates = data['conversion_rates'];
          _isLoading = false;
        });
      } else {
        throw Exception('Gagal memuat kurs mata uang');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi kesalahan: $e')),
      );
      setState(() => _isLoading = false);
    }
  }
 
  void _convert() {
    if (_amountController.text.isEmpty || _rates.isEmpty) return;

    final amount = double.tryParse(_amountController.text);
    if (amount == null) return;

    final rate = _rates[_toCurrency];
    if (rate == null) {
      setState(() => _result = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kurs tidak ditemukan')),
      );
      return;
    }

    final converted = amount * rate;
    setState(() {
      _result = converted;
    });

    _saveHistory({
      "from": _fromCurrency,
      "to": _toCurrency,
      "amount": amount,
      "result": converted,
    });
  }

  Future<void> _saveHistory(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList("history") ?? [];
    history.add(jsonEncode(data));
    await prefs.setStringList("history", history);
  }

  Future<void> _saveFavorite() async {
    if (_result == null) return;
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList("favorites") ?? [];

    final data = {
      "from": _fromCurrency,
      "to": _toCurrency,
      "amount": double.tryParse(_amountController.text) ?? 0,
      "result": _result!,
    };

    favorites.add(jsonEncode(data));
    await prefs.setStringList("favorites", favorites);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Ditambahkan ke favorit ⭐")),
    );
  }

  Future<void> _showCurrencyPicker(
      {required String current, required Function(String) onSelected}) async {
    final selectedCurrency = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => CurrencyPicker(
        currencies: _currencies,
        initialCurrency: current,
      ),
    );
    if (selectedCurrency != null) {
      setState(() {
        onSelected(selectedCurrency);
      });
      // Jika from currency berubah, fetch rates lagi
      if (onSelected.toString().contains('_fromCurrency')) {
        _fetchRates();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Currency Converter 💱"),
        actions: [
          IconButton(
            icon: const Icon(Icons.star),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FavoritesScreen()),
              );
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Amount Input
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    decoration: const InputDecoration(
                      labelText: "Jumlah Uang",
                      border: InputBorder.none,
                      prefixIcon: Icon(Icons.attach_money, size: 28),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Currency Pickers
              Row(
                children: [
                  Expanded(
                    child: _buildCurrencySelector(
                      label: "Dari",
                      currency: _fromCurrency,
                      onTap: () => _showCurrencyPicker(
                          current: _fromCurrency,
                          onSelected: (val) => _fromCurrency = val),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Icon(Icons.arrow_forward_ios, color: Colors.grey),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildCurrencySelector(
                      label: "Ke",
                      currency: _toCurrency,
                      onTap: () => _showCurrencyPicker(
                          current: _toCurrency,
                          onSelected: (val) => _toCurrency = val),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Convert Button
              ElevatedButton(
                onPressed: _isLoading ? null : _convert,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text("Konversi", style: TextStyle(fontSize: 18)),
              ),
              const SizedBox(height: 24),

              // Result Display
              if (_result != null)
                Card(
                  color: Colors.lightBlue.shade50,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  elevation: 6,
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${_amountController.text} $_fromCurrency",
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.blue.shade800,
                              fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        const Icon(Icons.trending_down,
                            color: Colors.grey, size: 28),
                        const SizedBox(height: 8),
                        Text(
                          "= ${_result!.toStringAsFixed(2)} $_toCurrency",
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: Colors.black, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _saveFavorite,
                          icon: const Icon(Icons.star_outline),
                          label: const Text("Simpan ke Favorit"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber.shade700,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCurrencySelector(
      {required String label, required String currency, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400, width: 1.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
            const SizedBox(height: 4),
            Row(
              children: [
                Text(currency, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const Spacer(),
                const Icon(Icons.search, color: Colors.grey),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class CurrencyPicker extends StatefulWidget {
  final List<String> currencies;
  final String initialCurrency;

  const CurrencyPicker({
    Key? key,
    required this.currencies,
    required this.initialCurrency,
  }) : super(key: key);

  @override
  State<CurrencyPicker> createState() => _CurrencyPickerState();
}

class _CurrencyPickerState extends State<CurrencyPicker> {
  final TextEditingController _searchController = TextEditingController();
  List<String> _filteredCurrencies = [];

  @override
  void initState() {
    super.initState();
    _filteredCurrencies = widget.currencies;
  }

  void _filterCurrencies(String query) {
    setState(() {
      _filteredCurrencies = widget.currencies
          .where((currency) =>
              currency.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: _filterCurrencies,
              decoration: InputDecoration(
                labelText: "Cari mata uang",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _filteredCurrencies.length,
              itemBuilder: (context, index) {
                final currency = _filteredCurrencies[index];
                final isSelected = currency == widget.initialCurrency;
                return ListTile(
                  title: Text(currency),
                  trailing: isSelected ? const Icon(Icons.check, color: Colors.green) : null,
                  onTap: () => Navigator.of(context).pop(currency),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}