import '../models/bible_verse_model.dart';
import 'database_helper.dart';

class BibleDao {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Table name
  static const String tableName = 'bible_verses';

  // Get verses by book and chapter
  Future<List<BibleVerse>> getVersesByChapter(
    String book,
    int chapter, {
    String language = 'english',
  }) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'book = ? AND chapter = ? AND language = ?',
      whereArgs: [book, chapter, language],
      orderBy: 'verse ASC',
    );

    return maps.map((map) => BibleVerse.fromMap(map)).toList();
  }

  // Get specific verse
  Future<BibleVerse?> getVerse(
    String book,
    int chapter,
    int verse, {
    String language = 'english',
  }) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'book = ? AND chapter = ? AND verse = ? AND language = ?',
      whereArgs: [book, chapter, verse, language],
    );

    if (maps.isNotEmpty) {
      return BibleVerse.fromMap(maps.first);
    }
    return null;
  }

  // Search Bible
  Future<List<BibleVerse>> searchBible(
    String query, {
    String language = 'english',
  }) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'text LIKE ? AND language = ?',
      whereArgs: ['%$query%', language],
      orderBy: 'book, chapter, verse',
      limit: 50,
    );

    return maps.map((map) => BibleVerse.fromMap(map)).toList();
  }

  // Get favorite verses
  Future<List<BibleVerse>> getFavoriteVerses() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'isFavorite = ?',
      whereArgs: [1],
      orderBy: 'book, chapter, verse',
    );

    return maps.map((map) => BibleVerse.fromMap(map)).toList();
  }

  // Toggle favorite status
  Future<void> toggleFavorite(int verseId) async {
    final db = await _dbHelper.database;

    // Get current status
    final verse = await db.query(
      tableName,
      where: 'id = ?',
      whereArgs: [verseId],
    );

    if (verse.isNotEmpty) {
      final currentStatus = verse.first['isFavorite'] as int == 1;
      await db.update(
        tableName,
        {'isFavorite': currentStatus ? 0 : 1},
        where: 'id = ?',
        whereArgs: [verseId],
      );
    }
  }
}
