import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;
  double _fontSizeOffset = 0.0;
  bool _serviceMode = false;
  String _lastOpenedHymn = '';
  int _lastOpenedHymnId = 0;
  String _lastOpenedBook = 'SSS';
<<<<<<< HEAD
  String _bibleLanguage = 'english'; // 'english' or 'hausa'
=======
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076

  // Getters
  ThemeMode get themeMode => _themeMode;
  double get fontSizeOffset => _fontSizeOffset;
  bool get serviceMode => _serviceMode;
  String get lastOpenedHymn => _lastOpenedHymn;
  int get lastOpenedHymnId => _lastOpenedHymnId;
  String get lastOpenedBook => _lastOpenedBook;
<<<<<<< HEAD
  String get bibleLanguage => _bibleLanguage;
=======
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
<<<<<<< HEAD
    _themeMode =
        prefs.getBool('isDarkMode') == true ? ThemeMode.dark : ThemeMode.light;
=======
    _themeMode = prefs.getBool('isDarkMode') == true 
        ? ThemeMode.dark 
        : ThemeMode.light;
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
    _fontSizeOffset = prefs.getDouble('fontSizeOffset') ?? 0.0;
    _serviceMode = prefs.getBool('serviceMode') ?? false;
    _lastOpenedHymn = prefs.getString('lastOpenedHymn') ?? '';
    _lastOpenedHymnId = prefs.getInt('lastOpenedHymnId') ?? 0;
    _lastOpenedBook = prefs.getString('lastOpenedBook') ?? 'SSS';
<<<<<<< HEAD
    _bibleLanguage = prefs.getString('bibleLanguage') ?? 'english';
=======
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    final prefs = await SharedPreferences.getInstance();
<<<<<<< HEAD
    _themeMode =
        _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
=======
    _themeMode = _themeMode == ThemeMode.light 
        ? ThemeMode.dark 
        : ThemeMode.light;
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
    await prefs.setBool('isDarkMode', _themeMode == ThemeMode.dark);
    notifyListeners();
  }

  Future<void> setFontSize(double offset) async {
    final prefs = await SharedPreferences.getInstance();
    _fontSizeOffset = offset;
    await prefs.setDouble('fontSizeOffset', offset);
    notifyListeners();
  }

  Future<void> toggleServiceMode() async {
    final prefs = await SharedPreferences.getInstance();
    _serviceMode = !_serviceMode;
    await prefs.setBool('serviceMode', _serviceMode);
    notifyListeners();
  }

  Future<void> saveLastOpened(String hymnTitle, int hymnId, String book) async {
    final prefs = await SharedPreferences.getInstance();
    _lastOpenedHymn = hymnTitle;
    _lastOpenedHymnId = hymnId;
    _lastOpenedBook = book;
    await prefs.setString('lastOpenedHymn', hymnTitle);
    await prefs.setInt('lastOpenedHymnId', hymnId);
    await prefs.setString('lastOpenedBook', book);
    notifyListeners();
  }
<<<<<<< HEAD

  Future<void> setBibleLanguage(String language) async {
    final prefs = await SharedPreferences.getInstance();
    _bibleLanguage = language;
    await prefs.setString('bibleLanguage', language);
    notifyListeners();
  }
}
=======
}
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
