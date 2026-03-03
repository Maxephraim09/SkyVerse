import 'dart:io';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/hymn_model.dart';
import '../models/bible_verse_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, 'skyverse.db');
    
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create hymns table
    await db.execute('''
      CREATE TABLE hymns (
        id INTEGER PRIMARY KEY,
        number INTEGER NOT NULL,
        title TEXT NOT NULL,
        titleHausa TEXT,
        content TEXT NOT NULL,
        contentHausa TEXT,
        hymnBook TEXT NOT NULL,
        crossReferenceId INTEGER,
        crossReferenceBook TEXT,
        crossReferenceNumber INTEGER,
        meter TEXT,
        composer TEXT,
        isFavorite INTEGER DEFAULT 0
      )
    ''');

    // Create bible verses table
    await db.execute('''
      CREATE TABLE bible_verses (
        id INTEGER PRIMARY KEY,
        book TEXT NOT NULL,
        chapter INTEGER NOT NULL,
        verse INTEGER NOT NULL,
        text TEXT NOT NULL,
        isFavorite INTEGER DEFAULT 0
      )
    ''');

    // Create favorites table for quick access
    await db.execute('''
      CREATE TABLE favorites (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        itemType TEXT NOT NULL,
        itemId INTEGER NOT NULL,
        addedDate TEXT NOT NULL
      )
    ''');

    // Create indexes for better performance
    await db.execute('CREATE INDEX idx_hymns_book ON hymns(hymnBook)');
    await db.execute('CREATE INDEX idx_hymns_number ON hymns(number)');
    await db.execute('CREATE INDEX idx_bible_ref ON bible_verses(book, chapter, verse)');
    
    // Load initial data
    await _loadInitialData(db);
  }

  Future<void> _loadInitialData(Database db) async {
    try {
      // Check if data already exists
      final count = Sqflite.firstIntValue(
        await db.rawQuery('SELECT COUNT(*) FROM hymns')
      ) ?? 0;
      
      if (count > 0) {
        print('Data already loaded, skipping initial load');
        return;
      }

      // Load SS&S hymns
      try {
        final sssData = await rootBundle.loadString('assets/data/sss_hymns.json');
        final List<dynamic> sssHymns = json.decode(sssData);
        
        final batch = db.batch();
        for (var hymn in sssHymns) {
          batch.insert('hymns', {
            'id': hymn['id'] as int,
            'number': hymn['number'] as int,
            'title': hymn['title'] as String,
            'titleHausa': hymn['titleHausa'] as String? ?? '',
            'content': hymn['content'] as String,
            'contentHausa': hymn['contentHausa'] as String? ?? '',
            'hymnBook': 'SSS',
            'crossReferenceId': hymn['crossReferenceId'] as int?,
            'crossReferenceBook': hymn['crossReferenceBook'] as String?,
            'crossReferenceNumber': hymn['crossReferenceNumber'] as int?,
            'meter': hymn['meter'] as String?,
            'composer': hymn['composer'] as String?,
          });
        }
        await batch.commit();
        print('Loaded ${sssHymns.length} SSS hymns');
      } catch (e) {
        print('Error loading SSS hymns: $e');
      }

      // Load LW hymns
      try {
        final lwData = await rootBundle.loadString('assets/data/lw_hymns.json');
        final List<dynamic> lwHymns = json.decode(lwData);
        
        final batch = db.batch();
        for (var hymn in lwHymns) {
          batch.insert('hymns', {
            'id': hymn['id'] as int,
            'number': hymn['number'] as int,
            'title': hymn['title'] as String,
            'titleHausa': hymn['titleHausa'] as String? ?? '',
            'content': hymn['content'] as String,
            'contentHausa': hymn['contentHausa'] as String? ?? '',
            'hymnBook': 'LW',
            'crossReferenceId': hymn['crossReferenceId'] as int?,
            'crossReferenceBook': hymn['crossReferenceBook'] as String?,
            'crossReferenceNumber': hymn['crossReferenceNumber'] as int?,
            'meter': hymn['meter'] as String?,
            'composer': hymn['composer'] as String?,
          });
        }
        await batch.commit();
        print('Loaded ${lwHymns.length} LW hymns');
      } catch (e) {
        print('Error loading LW hymns: $e');
      }

      // Load Bible verses
      try {
        final bibleData = await rootBundle.loadString('assets/data/bible.json');
        final List<dynamic> bibleVerses = json.decode(bibleData);
        
        // Insert in batches for better performance
        const batchSize = 500;
        for (var i = 0; i < bibleVerses.length; i += batchSize) {
          final batch = db.batch();
          final end = (i + batchSize < bibleVerses.length) ? i + batchSize : bibleVerses.length;
          
          for (var j = i; j < end; j++) {
            final verse = bibleVerses[j];
            batch.insert('bible_verses', {
              'id': verse['id'] as int,
              'book': verse['book'] as String,
              'chapter': verse['chapter'] as int,
              'verse': verse['verse'] as int,
              'text': verse['text'] as String,
            });
          }
          
          await batch.commit();
        }
        print('Loaded ${bibleVerses.length} Bible verses');
      } catch (e) {
        print('Error loading Bible verses: $e');
      }
    } catch (e) {
      print('Error loading initial data: $e');
    }
  }

  // Hymn operations
  Future<List<Hymn>> getHymns(String hymnBook) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'hymns',
      where: 'hymnBook = ?',
      whereArgs: [hymnBook],
      orderBy: 'number ASC',
    );
    
    return maps.map((map) => Hymn.fromMap(map)).toList();
  }

  Future<Hymn?> getHymnById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'hymns',
      where: 'id = ?',
      whereArgs: [id],
    );
    
    if (maps.isNotEmpty) {
      return Hymn.fromMap(maps.first);
    }
    return null;
  }

  Future<Hymn?> getHymnByNumber(int number, String hymnBook) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'hymns',
      where: 'number = ? AND hymnBook = ?',
      whereArgs: [number, hymnBook],
    );
    
    if (maps.isNotEmpty) {
      return Hymn.fromMap(maps.first);
    }
    return null;
  }

  // Bible operations
  Future<List<BibleVerse>> getBibleVerses(String book, int chapter) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'bible_verses',
      where: 'book = ? AND chapter = ?',
      whereArgs: [book, chapter],
      orderBy: 'verse ASC',
    );
    
    return maps.map((map) => BibleVerse.fromMap(map)).toList();
  }

  Future<BibleVerse?> getBibleVerse(String book, int chapter, int verse) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'bible_verses',
      where: 'book = ? AND chapter = ? AND verse = ?',
      whereArgs: [book, chapter, verse],
    );
    
    if (maps.isNotEmpty) {
      return BibleVerse.fromMap(maps.first);
    }
    return null;
  }

  Future<List<String>> getAllBibleBooks() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT DISTINCT book FROM bible_verses ORDER BY book'
    );
    return result.map((row) => row['book'] as String).toList();
  }

  Future<int> getMaxChapter(String book) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT MAX(chapter) as max_chapter FROM bible_verses WHERE book = ?',
      [book],
    );
    return (result.first['max_chapter'] as int?) ?? 1;
  }

  // Search operations
  Future<List<Hymn>> searchHymns(String query) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'hymns',
      where: 'title LIKE ? OR content LIKE ? OR number LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
      orderBy: 'number ASC',
      limit: 50,
    );
    
    return maps.map((map) => Hymn.fromMap(map)).toList();
  }

  Future<List<BibleVerse>> searchBible(String query) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'bible_verses',
      where: 'text LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'book, chapter, verse',
      limit: 50,
    );
    
    return maps.map((map) => BibleVerse.fromMap(map)).toList();
  }

  Future<List<dynamic>> searchAll(String query) async {
    final hymns = await searchHymns(query);
    final bibleVerses = await searchBible(query);
    
    final results = <dynamic>[];
    results.addAll(hymns);
    results.addAll(bibleVerses);
    
    return results;
  }

  // Favorite operations
  Future<void> toggleFavorite(String itemType, int itemId) async {
    final db = await database;
    
    if (itemType == 'hymn') {
      // Get current favorite status
      final hymn = await db.query(
        'hymns',
        where: 'id = ?',
        whereArgs: [itemId],
      );
      
      if (hymn.isNotEmpty) {
        final currentValue = hymn.first['isFavorite'] as int;
        final newValue = currentValue == 1 ? 0 : 1;
        
        await db.update(
          'hymns',
          {'isFavorite': newValue},
          where: 'id = ?',
          whereArgs: [itemId],
        );
        
        // Update favorites table
        if (newValue == 1) {
          await db.insert('favorites', {
            'itemType': 'hymn',
            'itemId': itemId,
            'addedDate': DateTime.now().toIso8601String(),
          });
        } else {
          await db.delete(
            'favorites',
            where: 'itemType = ? AND itemId = ?',
            whereArgs: ['hymn', itemId],
          );
        }
      }
    } else if (itemType == 'bible') {
      // Get current favorite status
      final verse = await db.query(
        'bible_verses',
        where: 'id = ?',
        whereArgs: [itemId],
      );
      
      if (verse.isNotEmpty) {
        final currentValue = verse.first['isFavorite'] as int;
        final newValue = currentValue == 1 ? 0 : 1;
        
        await db.update(
          'bible_verses',
          {'isFavorite': newValue},
          where: 'id = ?',
          whereArgs: [itemId],
        );
        
        // Update favorites table
        if (newValue == 1) {
          await db.insert('favorites', {
            'itemType': 'bible',
            'itemId': itemId,
            'addedDate': DateTime.now().toIso8601String(),
          });
        } else {
          await db.delete(
            'favorites',
            where: 'itemType = ? AND itemId = ?',
            whereArgs: ['bible', itemId],
          );
        }
      }
    }
  }

  Future<List<dynamic>> getAllFavorites() async {
    final db = await database;
    final favorites = <dynamic>[];
    
    // Get favorite hymns
    final hymnFavorites = await db.query(
      'hymns',
      where: 'isFavorite = ?',
      whereArgs: [1],
      orderBy: 'number ASC',
    );
    
    favorites.addAll(hymnFavorites.map((map) => Hymn.fromMap(map)));
    
    // Get favorite Bible verses
    final bibleFavorites = await db.query(
      'bible_verses',
      where: 'isFavorite = ?',
      whereArgs: [1],
      orderBy: 'book, chapter, verse',
    );
    
    favorites.addAll(bibleFavorites.map((map) => BibleVerse.fromMap(map)));
    
    return favorites;
  }

  Future<void> removeFavorite(String itemType, int itemId) async {
    final db = await database;
    
    if (itemType == 'hymn') {
      await db.update(
        'hymns',
        {'isFavorite': 0},
        where: 'id = ?',
        whereArgs: [itemId],
      );
    } else if (itemType == 'bible') {
      await db.update(
        'bible_verses',
        {'isFavorite': 0},
        where: 'id = ?',
        whereArgs: [itemId],
      );
    }
    
    await db.delete(
      'favorites',
      where: 'itemType = ? AND itemId = ?',
      whereArgs: [itemType, itemId],
    );
  }

  Future<bool> checkFavorite(String itemType, int itemId) async {
    final db = await database;
    
    if (itemType == 'hymn') {
      final result = await db.query(
        'hymns',
        columns: ['isFavorite'],
        where: 'id = ?',
        whereArgs: [itemId],
      );
      return result.isNotEmpty && (result.first['isFavorite'] as int) == 1;
    } else if (itemType == 'bible') {
      final result = await db.query(
        'bible_verses',
        columns: ['isFavorite'],
        where: 'id = ?',
        whereArgs: [itemId],
      );
      return result.isNotEmpty && (result.first['isFavorite'] as int) == 1;
    }
    
    return false;
  }

  Future<int> getFavoriteCount(String itemType) async {
    final db = await database;
    
    if (itemType == 'hymn') {
      final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM hymns WHERE isFavorite = 1'
      );
      return Sqflite.firstIntValue(result) ?? 0;
    } else if (itemType == 'bible') {
      final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM bible_verses WHERE isFavorite = 1'
      );
      return Sqflite.firstIntValue(result) ?? 0;
    }
    
    return 0;
  }

  // Navigation operations
  Future<Hymn?> getAdjacentHymn(int currentId, String hymnBook, int direction) async {
    final db = await database;
    
    // Get current hymn to know its number
    final current = await getHymnById(currentId);
    if (current == null) return null;
    
    final List<Map<String, dynamic>> maps = await db.query(
      'hymns',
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

  Future<Hymn?> getFirstHymn(String hymnBook) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'hymns',
      where: 'hymnBook = ?',
      whereArgs: [hymnBook],
      orderBy: 'number ASC',
      limit: 1,
    );
    
    if (maps.isNotEmpty) {
      return Hymn.fromMap(maps.first);
    }
    return null;
  }

  Future<Hymn?> getLastHymn(String hymnBook) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'hymns',
      where: 'hymnBook = ?',
      whereArgs: [hymnBook],
      orderBy: 'number DESC',
      limit: 1,
    );
    
    if (maps.isNotEmpty) {
      return Hymn.fromMap(maps.first);
    }
    return null;
  }

  // Utility operations
  Future<int> getHymnCount(String hymnBook) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM hymns WHERE hymnBook = ?',
      [hymnBook],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> getBibleVerseCount() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM bible_verses'
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<void> clearAllData() async {
    final db = await database;
    await db.delete('favorites');
    await db.delete('bible_verses');
    await db.delete('hymns');
  }

  Future<void> resetDatabase() async {
    await clearAllData();
    await _onCreate(await database, 1);
  }

  // Get database statistics
  Future<Map<String, int>> getDatabaseStats() async {
    final hymnCountSSS = await getHymnCount('SSS');
    final hymnCountLW = await getHymnCount('LW');
    final bibleCount = await getBibleVerseCount();
    final favoriteCount = await getFavoriteCount('hymn') + await getFavoriteCount('bible');
    
    return {
      'sss_hymns': hymnCountSSS,
      'lw_hymns': hymnCountLW,
      'total_hymns': hymnCountSSS + hymnCountLW,
      'bible_verses': bibleCount,
      'favorites': favoriteCount,
    };
  }
}