import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/folder.dart';
import '../models/flashcard_set.dart';
import '../models/flashcard.dart';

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
    String path = join(await getDatabasesPath(), 'quizlet_analog.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE folders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE flashcard_sets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT,
        folder_id INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (folder_id) REFERENCES folders (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE flashcards (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        term TEXT NOT NULL,
        definition TEXT NOT NULL,
        set_id INTEGER NOT NULL,
        weight REAL NOT NULL DEFAULT 1.0,
        correct_answers INTEGER NOT NULL DEFAULT 0,
        incorrect_answers INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        last_studied TEXT NOT NULL,
        FOREIGN KEY (set_id) REFERENCES flashcard_sets (id) ON DELETE CASCADE
      )
    ''');
  }

  // Folder operations
  Future<int> insertFolder(Folder folder) async {
    final db = await database;
    return await db.insert('folders', folder.toMap());
  }

  Future<List<Folder>> getFolders() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('folders', orderBy: 'created_at DESC');
    return List.generate(maps.length, (i) => Folder.fromMap(maps[i]));
  }

  Future<Folder?> getFolder(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('folders', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) {
      return Folder.fromMap(maps.first);
    }
    return null;
  }

  Future<void> updateFolder(Folder folder) async {
    final db = await database;
    await db.update('folders', folder.toMap(), where: 'id = ?', whereArgs: [folder.id]);
  }

  Future<void> deleteFolder(int id) async {
    final db = await database;
    await db.delete('folders', where: 'id = ?', whereArgs: [id]);
  }

  // FlashcardSet operations
  Future<int> insertFlashcardSet(FlashcardSet set) async {
    final db = await database;
    return await db.insert('flashcard_sets', set.toMap());
  }

  Future<List<FlashcardSet>> getFlashcardSets(int folderId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'flashcard_sets', 
      where: 'folder_id = ?', 
      whereArgs: [folderId],
      orderBy: 'created_at DESC'
    );
    return List.generate(maps.length, (i) => FlashcardSet.fromMap(maps[i]));
  }

  Future<FlashcardSet?> getFlashcardSet(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('flashcard_sets', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) {
      return FlashcardSet.fromMap(maps.first);
    }
    return null;
  }

  Future<void> updateFlashcardSet(FlashcardSet set) async {
    final db = await database;
    await db.update('flashcard_sets', set.toMap(), where: 'id = ?', whereArgs: [set.id]);
  }

  Future<void> deleteFlashcardSet(int id) async {
    final db = await database;
    await db.delete('flashcard_sets', where: 'id = ?', whereArgs: [id]);
  }

  // Flashcard operations
  Future<int> insertFlashcard(Flashcard flashcard) async {
    final db = await database;
    return await db.insert('flashcards', flashcard.toMap());
  }

  Future<List<Flashcard>> getFlashcards(int setId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'flashcards', 
      where: 'set_id = ?', 
      whereArgs: [setId],
      orderBy: 'created_at DESC'
    );
    return List.generate(maps.length, (i) => Flashcard.fromMap(maps[i]));
  }

  Future<List<Flashcard>> getProblemWords(int setId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'flashcards',
      where: 'set_id = ? AND (incorrect_answers + correct_answers) > 2',
      whereArgs: [setId],
      orderBy: 'weight DESC'
    );
    
    return List.generate(maps.length, (i) => Flashcard.fromMap(maps[i]))
        .where((card) => card.isProblemWord)
        .toList();
  }

  Future<Flashcard?> getFlashcard(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('flashcards', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) {
      return Flashcard.fromMap(maps.first);
    }
    return null;
  }

  Future<void> updateFlashcard(Flashcard flashcard) async {
    final db = await database;
    await db.update('flashcards', flashcard.toMap(), where: 'id = ?', whereArgs: [flashcard.id]);
  }

  Future<void> deleteFlashcard(int id) async {
    final db = await database;
    await db.delete('flashcards', where: 'id = ?', whereArgs: [id]);
  }

  // Statistics
  Future<Map<String, dynamic>> getSetStatistics(int setId) async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.rawQuery('''
      SELECT 
        COUNT(*) as total_cards,
        SUM(correct_answers) as total_correct,
        SUM(incorrect_answers) as total_incorrect,
        AVG(weight) as avg_weight,
        COUNT(CASE WHEN (incorrect_answers + correct_answers) > 2 
                   AND incorrect_answers > correct_answers THEN 1 END) as problem_words
      FROM flashcards 
      WHERE set_id = ?
    ''', [setId]);

    return result.first;
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}