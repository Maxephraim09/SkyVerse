import '../models/hymn_model.dart';
import 'database_helper.dart';

class HymnDao {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  
  // Table name
  static const String tableName = 'hymns';
  
  // Get all hymns by book
  Future<List<Hymn>> getHymnsByBook(String hymnBook) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'hymnBook = ?',
      whereArgs: [hymnBook],
      orderBy: 'number ASC',
    );
    
    return maps.map((map) => Hymn.fromMap(map)).toList();
  }

  // Get hymn by ID
  Future<Hymn?> getHymnById(int id) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
    
    if (maps.isNotEmpty) {
      return Hymn.fromMap(maps.first);
    }
    return null;
  }

  // Get hymn by number
  Future<Hymn?> getHymnByNumber(int number, String hymnBook) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'number = ? AND hymnBook = ?',
      whereArgs: [number, hymnBook],
    );
    
    if (maps.isNotEmpty) {
      return Hymn.fromMap(maps.first);
    }
    return null;
  }

  // Search hymns
  Future<List<Hymn>> searchHymns(String query) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'title LIKE ? OR content LIKE ? OR number LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
      orderBy: 'number ASC',
      limit: 50,
    );
    
    return maps.map((map) => Hymn.fromMap(map)).toList();
  }

  // Get favorite hymns
  Future<List<Hymn>> getFavoriteHymns() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'isFavorite = ?',
      whereArgs: [1],
      orderBy: 'number ASC',
    );
    
    return maps.map((map) => Hymn.fromMap(map)).toList();
  }

  // Toggle favorite status
  Future<void> toggleFavorite(int hymnId) async {
    final db = await _dbHelper.database;
    
    // Get current status
    final hymn = await db.query(
      tableName,
      where: 'id = ?',
      whereArgs: [hymnId],
    );
    
    if (hymn.isNotEmpty) {
      final currentStatus = hymn.first['isFavorite'] as int == 1;
      await db.update(
        tableName,
        {'isFavorite': currentStatus ? 0 : 1},
        where: 'id = ?',
        whereArgs: [hymnId],
      );
    }
  }

  // Get adjacent hymn for swipe navigation
  Future<Hymn?> getAdjacentHymn(int currentId, String hymnBook, int direction) async {
    final db = await _dbHelper.database;
    
    // Get current hymn to know its number
    final current = await getHymnById(currentId);
    if (current == null) return null;
    
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'hymnBook = ? AND number ${direction > 0 ? '>' : '<'} ?',
      whereArgs: [hymnBook, current.number],
      orderBy: 'number ${direction > 0 ? 'ASC' : 'DESC'}',
      limit: 1,
    );
    
    if (maps.isNotEmpty) {
      return Hymn.fromMap(maps.first);
    }
    
    return null;
  }
}