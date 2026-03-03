import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/hymn_model.dart';

class HymnProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Hymn> _sssHymns = [];
  List<Hymn> _lwHymns = [];
  Hymn? _currentHymn;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<Hymn> get sssHymns => _sssHymns;
  List<Hymn> get lwHymns => _lwHymns;
  Hymn? get currentHymn => _currentHymn;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Load all hymns
  Future<void> loadHymns() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Load both hymn books in parallel for better performance
      final results = await Future.wait([
        _dbHelper.getHymns('SSS'),
        _dbHelper.getHymns('LW'),
      ]);
      
      _sssHymns = results[0];
      _lwHymns = results[1];
      
      print('Loaded ${_sssHymns.length} SSS hymns and ${_lwHymns.length} LW hymns');
    } catch (e) {
      _errorMessage = 'Error loading hymns: $e';
      print(_errorMessage);
    }

    _isLoading = false;
    notifyListeners();
  }

  // Load single hymn by ID
  Future<void> loadHymnById(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentHymn = await _dbHelper.getHymnById(id);
      if (_currentHymn == null) {
        _errorMessage = 'Hymn not found with ID: $id';
      }
    } catch (e) {
      _errorMessage = 'Error loading hymn: $e';
      print(_errorMessage);
    }

    _isLoading = false;
    notifyListeners();
  }

  // Get cross-referenced hymn
  Future<Hymn?> getCrossReferencedHymn(Hymn hymn) async {
    if (hymn.crossReferenceId == null) return null;
    
    try {
      return await _dbHelper.getHymnById(hymn.crossReferenceId!);
    } catch (e) {
      print('Error loading cross referenced hymn: $e');
      return null;
    }
  }

  // Search hymns (single method - removed duplicate)
  List<Hymn> searchHymns(String query, {String? hymnBook}) {
    if (query.isEmpty) return [];
    
    query = query.toLowerCase();
    final results = <Hymn>[];
    
    try {
      if (hymnBook == null || hymnBook == 'SSS') {
        results.addAll(_sssHymns.where((hymn) =>
            hymn.title.toLowerCase().contains(query) ||
            hymn.number.toString().contains(query) ||
            hymn.content.toLowerCase().contains(query)));
      }
      
      if (hymnBook == null || hymnBook == 'LW') {
        results.addAll(_lwHymns.where((hymn) =>
            hymn.title.toLowerCase().contains(query) ||
            hymn.titleHausa.toLowerCase().contains(query) ||
            hymn.number.toString().contains(query) ||
            hymn.contentHausa.toLowerCase().contains(query)));
      }
    } catch (e) {
      print('Error searching hymns: $e');
    }
    
    return results;
  }

  // Set current hymn
  void setCurrentHymn(Hymn hymn) {
    _currentHymn = hymn;
    notifyListeners();
  }

  // Clear current hymn
  void clearCurrentHymn() {
    _currentHymn = null;
    notifyListeners();
  }

  // Get hymn by number and book
  Future<Hymn?> getHymnByNumber(int number, String hymnBook) async {
    try {
      return await _dbHelper.getHymnByNumber(number, hymnBook);
    } catch (e) {
      print('Error getting hymn by number: $e');
      return null;
    }
  }

  // Refresh hymns (reload from database)
  Future<void> refreshHymns() async {
    await loadHymns();
  }

  // Get total count of hymns
  int getTotalHymnCount() {
    return _sssHymns.length + _lwHymns.length;
  }

  // Get hymns by book with pagination
  List<Hymn> getHymnsByBookPaginated(String hymnBook, {int page = 0, int pageSize = 20}) {
    final hymns = hymnBook == 'SSS' ? _sssHymns : _lwHymns;
    final start = page * pageSize;
    final end = (start + pageSize) > hymns.length ? hymns.length : start + pageSize;
    
    if (start >= hymns.length) return [];
    
    return hymns.sublist(start, end);
  }

  // Toggle favorite status
  Future<void> toggleFavorite(int hymnId) async {
    try {
      await _dbHelper.toggleFavorite('hymn', hymnId);
      
      // Update local list status
      _updateFavoriteStatusInList(_sssHymns, hymnId);
      _updateFavoriteStatusInList(_lwHymns, hymnId);
      
      if (_currentHymn?.id == hymnId) {
        _currentHymn = await _dbHelper.getHymnById(hymnId);
      }
      
      notifyListeners();
    } catch (e) {
      print('Error toggling favorite: $e');
    }
  }

  // Helper method to update favorite status in lists
  void _updateFavoriteStatusInList(List<Hymn> hymns, int hymnId) {
    final index = hymns.indexWhere((h) => h.id == hymnId);
    if (index != -1) {
      final hymn = hymns[index];
      hymns[index] = Hymn(
        id: hymn.id,
        number: hymn.number,
        title: hymn.title,
        titleHausa: hymn.titleHausa,
        content: hymn.content,
        contentHausa: hymn.contentHausa,
        hymnBook: hymn.hymnBook,
        crossReferenceId: hymn.crossReferenceId,
        crossReferenceBook: hymn.crossReferenceBook,
        crossReferenceNumber: hymn.crossReferenceNumber,
        meter: hymn.meter,
        composer: hymn.composer,
        isFavorite: !hymn.isFavorite,
      );
    }
  }

  // Get next hymn in current book
  Hymn? getNextHymn(Hymn currentHymn) {
    final hymns = currentHymn.hymnBook == 'SSS' ? _sssHymns : _lwHymns;
    final currentIndex = hymns.indexWhere((h) => h.id == currentHymn.id);
    
    if (currentIndex != -1 && currentIndex < hymns.length - 1) {
      return hymns[currentIndex + 1];
    }
    return null;
  }

  // Get previous hymn in current book
  Hymn? getPreviousHymn(Hymn currentHymn) {
    final hymns = currentHymn.hymnBook == 'SSS' ? _sssHymns : _lwHymns;
    final currentIndex = hymns.indexWhere((h) => h.id == currentHymn.id);
    
    if (currentIndex > 0) {
      return hymns[currentIndex - 1];
    }
    return null;
  }

  // Check if hymns are loaded
  bool get isHymnsLoaded => _sssHymns.isNotEmpty || _lwHymns.isNotEmpty;

  // Clear all data (useful for logout or reset)
  void clearAll() {
    _sssHymns = [];
    _lwHymns = [];
    _currentHymn = null;
    _errorMessage = null;
    notifyListeners();
  }
}