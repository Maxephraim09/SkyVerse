import '../models/bible_verse_model.dart';
import 'database_helper.dart';

class BibleDao {
  final DatabaseHelper _dbHelper = DatabaseHelper();
<<<<<<< HEAD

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

=======
  
  // Table name
  static const String tableName = 'bible_verses';
  
  // Get verses by book and chapter
  Future<List<BibleVerse>> getVersesByChapter(String book, int chapter) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'book = ? AND chapter = ?',
      whereArgs: [book, chapter],
      orderBy: 'verse ASC',
    );
    
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
    return maps.map((map) => BibleVerse.fromMap(map)).toList();
  }

  // Get specific verse
<<<<<<< HEAD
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

=======
  Future<BibleVerse?> getVerse(String book, int chapter, int verse) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'book = ? AND chapter = ? AND verse = ?',
      whereArgs: [book, chapter, verse],
    );
    
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
    if (maps.isNotEmpty) {
      return BibleVerse.fromMap(maps.first);
    }
    return null;
  }

  // Search Bible
<<<<<<< HEAD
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

=======
  Future<List<BibleVerse>> searchBible(String query) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'text LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'book, chapter, verse',
      limit: 50,
    );
    
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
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
<<<<<<< HEAD

=======
    
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
    return maps.map((map) => BibleVerse.fromMap(map)).toList();
  }

  // Toggle favorite status
  Future<void> toggleFavorite(int verseId) async {
    final db = await _dbHelper.database;
<<<<<<< HEAD

=======
    
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
    // Get current status
    final verse = await db.query(
      tableName,
      where: 'id = ?',
      whereArgs: [verseId],
    );
<<<<<<< HEAD

=======
    
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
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
<<<<<<< HEAD
}
=======
}
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
