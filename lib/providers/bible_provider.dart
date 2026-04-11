import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';
import '../models/bible_verse_model.dart';
import '../providers/settings_provider.dart';

class BibleProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final SettingsProvider _settingsProvider;

  // NABRE book list - matches the dataset format exactly
  static const List<String> nabreBooks = [
    'Genesis',
    'Exodus',
    'Leviticus',
    'Numbers',
    'Deuteronomy',
    'Joshua',
    'Judges',
    'Ruth',
    '1Samuel',
    '2Samuel',
    '1Kings',
    '2Kings',
    '1Chronicles',
    '2Chronicles',
    'Ezra',
    'Nehemiah',
    'Tobit',
    'Judith',
    'Esther',
    '1Maccabees',
    '2Maccabees',
    'Job',
    'Psalms',
    'Proverbs',
    'Ecclesiastes',
    'SongofSongs',
    'Wisdom',
    'Sirach',
    'Isaiah',
    'Jeremiah',
    'Lamentations',
    'Baruch',
    'Ezekiel',
    'Daniel',
    'Hosea',
    'Joel',
    'Amos',
    'Obadiah',
    'Jonah',
    'Micah',
    'Nahum',
    'Habakkuk',
    'Zephaniah',
    'Haggai',
    'Zechariah',
    'Malachi',
    'Matthew',
    'Mark',
    'Luke',
    'John',
    'Acts',
    'Romans',
    '1Corinthians',
    '2Corinthians',
    'Galatians',
    'Ephesians',
    'Philippians',
    'Colossians',
    '1Thessalonians',
    '2Thessalonians',
    '1Timothy',
    '2Timothy',
    'Titus',
    'Philemon',
    'Hebrews',
    'James',
    '1Peter',
    '2Peter',
    '1John',
    '2John',
    '3John',
    'Jude',
    'Revelation'
  ];

  // Display names for UI (formatted with spaces)
  static const Map<String, String> bookDisplayNames = {
    'Genesis': 'Genesis',
    'Exodus': 'Exodus',
    'Leviticus': 'Leviticus',
    'Numbers': 'Numbers',
    'Deuteronomy': 'Deuteronomy',
    'Joshua': 'Joshua',
    'Judges': 'Judges',
    'Ruth': 'Ruth',
    '1Samuel': '1 Samuel',
    '2Samuel': '2 Samuel',
    '1Kings': '1 Kings',
    '2Kings': '2 Kings',
    '1Chronicles': '1 Chronicles',
    '2Chronicles': '2 Chronicles',
    'Ezra': 'Ezra',
    'Nehemiah': 'Nehemiah',
    'Tobit': 'Tobit',
    'Judith': 'Judith',
    'Esther': 'Esther',
    '1Maccabees': '1 Maccabees',
    '2Maccabees': '2 Maccabees',
    'Job': 'Job',
    'Psalms': 'Psalms',
    'Proverbs': 'Proverbs',
    'Ecclesiastes': 'Ecclesiastes',
    'SongofSongs': 'Song of Songs',
    'Wisdom': 'Wisdom',
    'Sirach': 'Sirach',
    'Isaiah': 'Isaiah',
    'Jeremiah': 'Jeremiah',
    'Lamentations': 'Lamentations',
    'Baruch': 'Baruch',
    'Ezekiel': 'Ezekiel',
    'Daniel': 'Daniel',
    'Hosea': 'Hosea',
    'Joel': 'Joel',
    'Amos': 'Amos',
    'Obadiah': 'Obadiah',
    'Jonah': 'Jonah',
    'Micah': 'Micah',
    'Nahum': 'Nahum',
    'Habakkuk': 'Habakkuk',
    'Zephaniah': 'Zephaniah',
    'Haggai': 'Haggai',
    'Zechariah': 'Zechariah',
    'Malachi': 'Malachi',
    'Matthew': 'Matthew',
    'Mark': 'Mark',
    'Luke': 'Luke',
    'John': 'John',
    'Acts': 'Acts',
    'Romans': 'Romans',
    '1Corinthians': '1 Corinthians',
    '2Corinthians': '2 Corinthians',
    'Galatians': 'Galatians',
    'Ephesians': 'Ephesians',
    'Philippians': 'Philippians',
    'Colossians': 'Colossians',
    '1Thessalonians': '1 Thessalonians',
    '2Thessalonians': '2 Thessalonians',
    '1Timothy': '1 Timothy',
    '2Timothy': '2 Timothy',
    'Titus': 'Titus',
    'Philemon': 'Philemon',
    'Hebrews': 'Hebrews',
    'James': 'James',
    '1Peter': '1 Peter',
    '2Peter': '2 Peter',
    '1John': '1 John',
    '2John': '2 John',
    '3John': '3 John',
    'Jude': 'Jude',
    'Revelation': 'Revelation',
  };

  String _selectedBook = 'Genesis';
  int _selectedChapter = 1;
  List<BibleVerse> _currentVerses = [];
  bool _isLoading = false;
  bool _isHausaFallback = false;

  BibleProvider(this._settingsProvider) {
    // Listen to settings changes
    _settingsProvider.addListener(_onSettingsChanged);
  }

  void _onSettingsChanged() {
    // Reload verses if language changed
    if (_selectedBook.isNotEmpty && _selectedChapter > 0) {
      loadVerses(_selectedBook, _selectedChapter);
    }
  }

  String get selectedBook => _selectedBook;
  int get selectedChapter => _selectedChapter;
  List<BibleVerse> get currentVerses => _currentVerses;
  bool get isLoading => _isLoading;
  bool get isHausaFallback => _isHausaFallback;
  String get bibleLanguage => _settingsProvider.bibleLanguage;

  String getDisplayName(String book) => bookDisplayNames[book] ?? book;

  Future<List<int>> getChaptersForBook(String book) async {
    try {
      final verses = await _dbHelper.getBibleVersesByBook(
        book,
        language: bibleLanguage,
      );
      final chapters = <int>{};
      for (final verse in verses) {
        chapters.add(verse.chapter);
      }
      if (chapters.isEmpty && bibleLanguage == 'hausa') {
        final fallbackVerses = await _dbHelper.getBibleVersesByBook(
          book,
          language: 'english',
        );
        for (final verse in fallbackVerses) {
          chapters.add(verse.chapter);
        }
      }
      return chapters.toList()..sort();
    } catch (e) {
      print('Error getting chapters: $e');
      return [];
    }
  }

  Future<void> loadVerses(String book, int chapter) async {
    _isLoading = true;
    _selectedBook = book;
    _selectedChapter = chapter;
    _isHausaFallback = false;
    notifyListeners();

    try {
      _currentVerses = await _dbHelper.getBibleVerses(
        book,
        chapter,
        language: bibleLanguage,
      );

      if (_currentVerses.isEmpty && bibleLanguage == 'hausa') {
        _currentVerses = await _dbHelper.getBibleVerses(
          book,
          chapter,
          language: 'english',
        );
        _isHausaFallback = _currentVerses.isNotEmpty;
      }

      print('Loaded ${_currentVerses.length} verses for $book $chapter');
    } catch (e) {
      print('Error loading verses: $e');
      _currentVerses = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<BibleVerse?> getVerse(String book, int chapter, int verse) async {
    try {
      final verseItem = await _dbHelper.getBibleVerse(
        book,
        chapter,
        verse,
        language: bibleLanguage,
      );
      if (verseItem == null && bibleLanguage == 'hausa') {
        return await _dbHelper.getBibleVerse(
          book,
          chapter,
          verse,
          language: 'english',
        );
      }
      return verseItem;
    } catch (e) {
      print('Error getting verse: $e');
      return null;
    }
  }

  Future<void> toggleFavorite(int verseId) async {
    try {
      await _dbHelper.toggleBibleFavorite(verseId);
      notifyListeners();
    } catch (e) {
      print('Error toggling favorite: $e');
    }
  }

  @override
  void dispose() {
    _settingsProvider.removeListener(_onSettingsChanged);
    super.dispose();
  }
}
