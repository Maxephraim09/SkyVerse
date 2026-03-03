import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class FavoritesProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<dynamic> _favorites = [];

  List<dynamic> get favorites => _favorites;

  Future<void> loadFavorites() async {
    _favorites = await _dbHelper.getAllFavorites();
    notifyListeners();
  }

  Future<void> addFavorite(String itemType, int itemId) async {
    await _dbHelper.toggleFavorite(itemType, itemId);
    await loadFavorites();
  }

  Future<void> removeFavorite(String itemType, int itemId) async {
    await _dbHelper.removeFavorite(itemType, itemId);
    await loadFavorites();
  }

  Future<bool> isFavorite(String itemType, int itemId) async {
    return await _dbHelper.checkFavorite(itemType, itemId);
  }

  void refreshFavorites() {
    loadFavorites();
  }
}