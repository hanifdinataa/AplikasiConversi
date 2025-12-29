import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({Key? key}) : super(key: key);

  @override
  State createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Map<String, dynamic>> _favorites = [];
  List<Map<String, dynamic>> _history = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData(); 
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final favs = prefs.getStringList("favorites") ?? [];
    final hist = prefs.getStringList("history") ?? [];

    setState(() {
      _favorites = favs.map((e) => jsonDecode(e) as Map<String, dynamic>).toList();
      _history = hist.map((e) => jsonDecode(e) as Map<String, dynamic>).toList();
      _isLoading = false;
    });
  }

  Future<void> _removeFavorite(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    final favs = prefs.getStringList("favorites") ?? [];
    favs.remove(jsonEncode(data));
    await prefs.setStringList("favorites", favs);
    _loadData();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Favorit dihapus 🗑️")),
    );
  }

  Widget _buildTile(Map<String, dynamic> data, {bool isFavorite = false}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Icon(
          isFavorite ? Icons.star : Icons.history,
          color: isFavorite ? Colors.amber.shade700 : Colors.blue.shade700,
        ),
        title: Text(
          "${data["amount"]} ${data["from"]}",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          "= ${data["result"].toStringAsFixed(2)} ${data["to"]}",
          style: const TextStyle(fontSize: 16),
        ),
        trailing: isFavorite
            ? IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _removeFavorite(data),
              )
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Favorites & History"),
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildSectionHeader("Favorit"),
                  if (_favorites.isEmpty)
                    const Text("Belum ada favorit yang disimpan.")
                  else
                    ..._favorites.reversed.map((c) => _buildTile(c, isFavorite: true)),

                  const SizedBox(height: 24),
                  _buildSectionHeader("Histori"),
                  if (_history.isEmpty)
                    const Text("Belum ada riwayat konversi.")
                  else
                    ..._history.reversed.map((c) => _buildTile(c)),
                ],
              ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade800,
            ),
      ),
    );
  }
}