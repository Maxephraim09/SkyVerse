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
<<<<<<< HEAD

    // Check if data needs to be loaded
    await _ensureDataLoaded(_database!);

=======
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
    return _database!;
  }

  Future<Database> _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, 'skyverse.db');
<<<<<<< HEAD

    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            'ALTER TABLE bible_verses ADD COLUMN language TEXT NOT NULL DEFAULT "english"',
          );
          await db.execute(
            'UPDATE bible_verses SET language = "english" WHERE language IS NULL',
          );
        }
      },
=======
    
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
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
<<<<<<< HEAD
        language TEXT NOT NULL DEFAULT 'english',
=======
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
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
<<<<<<< HEAD
    await db.execute(
        'CREATE INDEX idx_bible_ref ON bible_verses(book, chapter, verse)');
    await db.execute('CREATE INDEX idx_bible_book ON bible_verses(book)');
    await db.execute('CREATE INDEX idx_bible_text ON bible_verses(text)');
    await db.execute('CREATE INDEX idx_hymns_favorite ON hymns(isFavorite)');
    await db
        .execute('CREATE INDEX idx_bible_favorite ON bible_verses(isFavorite)');

=======
    await db.execute('CREATE INDEX idx_bible_ref ON bible_verses(book, chapter, verse)');
    
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
    // Load initial data
    await _loadInitialData(db);
  }

<<<<<<< HEAD
  Future<void> _ensureDataLoaded(Database db) async {
    final hymnCount = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM hymns')) ??
        0;

    final bibleCount = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM bible_verses')) ??
        0;

    if (hymnCount == 0 || bibleCount == 0) {
      print('Data missing, loading initial data...');
      await _loadInitialData(db);
    } else {
      print('Data already loaded: $hymnCount hymns, $bibleCount Bible verses');
    }
  }

  Future<void> clearDatabase() async {
    final db = await database;
    await db.delete('hymns');
    await db.delete('bible_verses');
    await db.delete('favorites');
    print('Database cleared');
  }

  Future<void> _loadInitialData(Database db) async {
    try {
      // Check if data already exists
      final hymnCount = Sqflite.firstIntValue(
              await db.rawQuery('SELECT COUNT(*) FROM hymns')) ??
          0;

      final bibleCount = Sqflite.firstIntValue(
              await db.rawQuery('SELECT COUNT(*) FROM bible_verses')) ??
          0;

      print('Database check: $hymnCount hymns, $bibleCount Bible verses');

      if (hymnCount > 0 && bibleCount > 0) {
        print(
            'Data already loaded: $hymnCount hymns, $bibleCount Bible verses');
        return;
      }

      print('Loading initial data...');

      // Load SS&S hymns
      try {
        final sssData =
            await rootBundle.loadString('assets/data/sss_hymns.json');
        final List<dynamic> sssHymns = json.decode(sssData);
        print('Parsed ${sssHymns.length} SSS hymns from JSON');

=======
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
        
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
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
<<<<<<< HEAD
        print('Committed ${sssHymns.length} SSS hymns to database');
=======
        print('Loaded ${sssHymns.length} SSS hymns');
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
      } catch (e) {
        print('Error loading SSS hymns: $e');
      }

      // Load LW hymns
      try {
        final lwData = await rootBundle.loadString('assets/data/lw_hymns.json');
        final List<dynamic> lwHymns = json.decode(lwData);
<<<<<<< HEAD
        print('Parsed ${lwHymns.length} LW hymns from JSON');

=======
        
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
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
<<<<<<< HEAD
        print('Committed ${lwHymns.length} LW hymns to database');
=======
        print('Loaded ${lwHymns.length} LW hymns');
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
      } catch (e) {
        print('Error loading LW hymns: $e');
      }

<<<<<<< HEAD
      // Load English Bible verses
      try {
        final bibleData = await rootBundle.loadString('assets/data/bible.json');
        final List<dynamic> bibleVerses = json.decode(bibleData);

        print('Starting to load ${bibleVerses.length} English Bible verses...');

        // Insert in batches for better performance (increased batch size for large dataset)
        const batchSize = 1000;
        for (var i = 0; i < bibleVerses.length; i += batchSize) {
          final batch = db.batch();
          final end = (i + batchSize < bibleVerses.length)
              ? i + batchSize
              : bibleVerses.length;

=======
      // Load Bible verses
      try {
        final bibleData = await rootBundle.loadString('assets/data/bible.json');
        final List<dynamic> bibleVerses = json.decode(bibleData);
        
        // Insert in batches for better performance
        const batchSize = 500;
        for (var i = 0; i < bibleVerses.length; i += batchSize) {
          final batch = db.batch();
          final end = (i + batchSize < bibleVerses.length) ? i + batchSize : bibleVerses.length;
          
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
          for (var j = i; j < end; j++) {
            final verse = bibleVerses[j];
            batch.insert('bible_verses', {
              'id': verse['id'] as int,
              'book': verse['book'] as String,
              'chapter': verse['chapter'] as int,
              'verse': verse['verse'] as int,
              'text': verse['text'] as String,
<<<<<<< HEAD
              'language': 'english',
            });
          }

          await batch.commit();
          print('Loaded English verses ${i + 1} to $end...');
        }
        print(
            '✓ Loaded ${bibleVerses.length} English Bible verses successfully');
      } catch (e) {
        print('Error loading English Bible verses: $e');
      }

      // Load Hausa Bible verses
      try {
        final hausaBibleData =
            await rootBundle.loadString('assets/data/hausa_bible.json');
        final List<dynamic> hausaVerses = json.decode(hausaBibleData);

        print('Starting to load ${hausaVerses.length} Hausa Bible verses...');

        const batchSize = 500;
        for (var i = 0; i < hausaVerses.length; i += batchSize) {
          final batch = db.batch();
          final end = (i + batchSize < hausaVerses.length)
              ? i + batchSize
              : hausaVerses.length;

          for (var j = i; j < end; j++) {
            final verse = hausaVerses[j];
            batch.insert('bible_verses', {
              'id': (35091 + j + 1),
              'book': verse['book'] as String,
              'chapter': verse['chapter'] as int,
              'verse': verse['verse'] as int,
              'text': verse['text'] as String,
              'language': 'hausa',
            });
          }

          await batch.commit();
          print('Loaded Hausa verses ${i + 1} to $end...');
        }
        print('✓ Loaded ${hausaVerses.length} Hausa Bible verses successfully');
      } catch (e) {
        print('Error loading Hausa Bible verses: $e');
=======
            });
          }
          
          await batch.commit();
        }
        print('Loaded ${bibleVerses.length} Bible verses');
      } catch (e) {
        print('Error loading Bible verses: $e');
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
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
<<<<<<< HEAD

=======
    
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
    return maps.map((map) => Hymn.fromMap(map)).toList();
  }

  Future<Hymn?> getHymnById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'hymns',
      where: 'id = ?',
      whereArgs: [id],
    );
<<<<<<< HEAD

=======
    
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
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
<<<<<<< HEAD

=======
    
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
    if (maps.isNotEmpty) {
      return Hymn.fromMap(maps.first);
    }
    return null;
  }

  // Bible operations
<<<<<<< HEAD
  Future<List<BibleVerse>> getBibleVerses(
    String book,
    int chapter, {
    String language = 'english',
  }) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'bible_verses',
      where: 'book = ? AND chapter = ? AND language = ?',
      whereArgs: [book, chapter, language],
      orderBy: 'verse ASC',
    );

    return maps.map((map) => BibleVerse.fromMap(map)).toList();
  }

  Future<BibleVerse?> getBibleVerse(
    String book,
    int chapter,
    int verse, {
    String language = 'english',
  }) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'bible_verses',
      where: 'book = ? AND chapter = ? AND verse = ? AND language = ?',
      whereArgs: [book, chapter, verse, language],
    );

=======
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
    
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
    if (maps.isNotEmpty) {
      return BibleVerse.fromMap(maps.first);
    }
    return null;
  }

  Future<List<String>> getAllBibleBooks() async {
    final db = await database;
<<<<<<< HEAD
    final result = await db
        .rawQuery('SELECT DISTINCT book FROM bible_verses ORDER BY book');
=======
    final result = await db.rawQuery(
      'SELECT DISTINCT book FROM bible_verses ORDER BY book'
    );
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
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

<<<<<<< HEAD
  Future<List<BibleVerse>> getBibleVersesByBook(
    String book, {
    String language = 'english',
  }) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'bible_verses',
      where: 'book = ? AND language = ?',
      whereArgs: [book, language],
      orderBy: 'chapter ASC, verse ASC',
    );

    return maps.map((map) => BibleVerse.fromMap(map)).toList();
  }

  Future<void> toggleBibleFavorite(int verseId) async {
    final db = await database;

    // Get current status
    final verse = await db.query(
      'bible_verses',
      where: 'id = ?',
      whereArgs: [verseId],
    );

    if (verse.isNotEmpty) {
      final currentStatus = verse.first['isFavorite'] as int == 1;
      await db.update(
        'bible_verses',
        {'isFavorite': currentStatus ? 0 : 1},
        where: 'id = ?',
        whereArgs: [verseId],
      );
    }
  }

=======
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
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
<<<<<<< HEAD

    return maps.map((map) => Hymn.fromMap(map)).toList();
  }

  Future<List<BibleVerse>> searchBible(
    String query, {
    String language = 'english',
  }) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'bible_verses',
      where: 'text LIKE ? AND language = ?',
      whereArgs: ['%$query%', language],
      orderBy: 'book, chapter, verse',
      limit: 50,
    );

=======
    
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
    
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
    return maps.map((map) => BibleVerse.fromMap(map)).toList();
  }

  Future<List<dynamic>> searchAll(String query) async {
    final hymns = await searchHymns(query);
    final bibleVerses = await searchBible(query);
<<<<<<< HEAD

    final results = <dynamic>[];
    results.addAll(hymns);
    results.addAll(bibleVerses);

=======
    
    final results = <dynamic>[];
    results.addAll(hymns);
    results.addAll(bibleVerses);
    
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
    return results;
  }

  // Favorite operations
  Future<void> toggleFavorite(String itemType, int itemId) async {
    final db = await database;
<<<<<<< HEAD

=======
    
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
    if (itemType == 'hymn') {
      // Get current favorite status
      final hymn = await db.query(
        'hymns',
        where: 'id = ?',
        whereArgs: [itemId],
      );
<<<<<<< HEAD

      if (hymn.isNotEmpty) {
        final currentValue = hymn.first['isFavorite'] as int;
        final newValue = currentValue == 1 ? 0 : 1;

=======
      
      if (hymn.isNotEmpty) {
        final currentValue = hymn.first['isFavorite'] as int;
        final newValue = currentValue == 1 ? 0 : 1;
        
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
        await db.update(
          'hymns',
          {'isFavorite': newValue},
          where: 'id = ?',
          whereArgs: [itemId],
        );
<<<<<<< HEAD

=======
        
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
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
<<<<<<< HEAD

      if (verse.isNotEmpty) {
        final currentValue = verse.first['isFavorite'] as int;
        final newValue = currentValue == 1 ? 0 : 1;

=======
      
      if (verse.isNotEmpty) {
        final currentValue = verse.first['isFavorite'] as int;
        final newValue = currentValue == 1 ? 0 : 1;
        
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
        await db.update(
          'bible_verses',
          {'isFavorite': newValue},
          where: 'id = ?',
          whereArgs: [itemId],
        );
<<<<<<< HEAD

=======
        
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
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
<<<<<<< HEAD

=======
    
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
    // Get favorite hymns
    final hymnFavorites = await db.query(
      'hymns',
      where: 'isFavorite = ?',
      whereArgs: [1],
      orderBy: 'number ASC',
    );
<<<<<<< HEAD

    favorites.addAll(hymnFavorites.map((map) => Hymn.fromMap(map)));

=======
    
    favorites.addAll(hymnFavorites.map((map) => Hymn.fromMap(map)));
    
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
    // Get favorite Bible verses
    final bibleFavorites = await db.query(
      'bible_verses',
      where: 'isFavorite = ?',
      whereArgs: [1],
      orderBy: 'book, chapter, verse',
    );
<<<<<<< HEAD

    favorites.addAll(bibleFavorites.map((map) => BibleVerse.fromMap(map)));

=======
    
    favorites.addAll(bibleFavorites.map((map) => BibleVerse.fromMap(map)));
    
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
    return favorites;
  }

  Future<void> removeFavorite(String itemType, int itemId) async {
    final db = await database;
<<<<<<< HEAD

=======
    
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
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
<<<<<<< HEAD

=======
    
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
    await db.delete(
      'favorites',
      where: 'itemType = ? AND itemId = ?',
      whereArgs: [itemType, itemId],
    );
  }

  Future<bool> checkFavorite(String itemType, int itemId) async {
    final db = await database;
<<<<<<< HEAD

=======
    
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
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
<<<<<<< HEAD

=======
    
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
    return false;
  }

  Future<int> getFavoriteCount(String itemType) async {
    final db = await database;
<<<<<<< HEAD

    if (itemType == 'hymn') {
      final result = await db
          .rawQuery('SELECT COUNT(*) as count FROM hymns WHERE isFavorite = 1');
      return Sqflite.firstIntValue(result) ?? 0;
    } else if (itemType == 'bible') {
      final result = await db.rawQuery(
          'SELECT COUNT(*) as count FROM bible_verses WHERE isFavorite = 1');
      return Sqflite.firstIntValue(result) ?? 0;
    }

=======
    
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
    
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
    return 0;
  }

  // Navigation operations
<<<<<<< HEAD
  Future<Hymn?> getAdjacentHymn(
      int currentId, String hymnBook, int direction) async {
    final db = await database;

    // Get current hymn to know its number
    final current = await getHymnById(currentId);
    if (current == null) return null;

=======
  Future<Hymn?> getAdjacentHymn(int currentId, String hymnBook, int direction) async {
    final db = await database;
    
    // Get current hymn to know its number
    final current = await getHymnById(currentId);
    if (current == null) return null;
    
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
    final List<Map<String, dynamic>> maps = await db.query(
      'hymns',
      where: 'hymnBook = ? AND number ${direction > 0 ? '>' : '<'} ?',
      whereArgs: [hymnBook, current.number],
      orderBy: 'number ${direction > 0 ? 'ASC' : 'DESC'}',
      limit: 1,
    );
<<<<<<< HEAD

    if (maps.isNotEmpty) {
      return Hymn.fromMap(maps.first);
    }

=======
    
    if (maps.isNotEmpty) {
      return Hymn.fromMap(maps.first);
    }
    
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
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
<<<<<<< HEAD

=======
    
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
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
<<<<<<< HEAD

=======
    
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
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
<<<<<<< HEAD
    final result =
        await db.rawQuery('SELECT COUNT(*) as count FROM bible_verses');
=======
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM bible_verses'
    );
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<void> clearAllData() async {
    final db = await database;
    await db.delete('favorites');
    await db.delete('bible_verses');
    await db.delete('hymns');
  }

  Future<void> resetDatabase() async {
<<<<<<< HEAD
    final db = await database;
    await db.delete('favorites');
    await db.delete('bible_verses');
    await db.delete('hymns');
    await _loadInitialData(db);
    print('Database reset and reloaded');
=======
    await clearAllData();
    await _onCreate(await database, 1);
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
  }

  // Get database statistics
  Future<Map<String, int>> getDatabaseStats() async {
    final hymnCountSSS = await getHymnCount('SSS');
    final hymnCountLW = await getHymnCount('LW');
    final bibleCount = await getBibleVerseCount();
<<<<<<< HEAD
    final favoriteCount =
        await getFavoriteCount('hymn') + await getFavoriteCount('bible');

=======
    final favoriteCount = await getFavoriteCount('hymn') + await getFavoriteCount('bible');
    
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
    return {
      'sss_hymns': hymnCountSSS,
      'lw_hymns': hymnCountLW,
      'total_hymns': hymnCountSSS + hymnCountLW,
      'bible_verses': bibleCount,
      'favorites': favoriteCount,
    };
  }
<<<<<<< HEAD
}
=======
}
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
