import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';
import 'dart:io';
import '../models/task_model.dart';
// Not modelini oluşturduysan buraya import etmelisin:
// import '../models/note_model.dart';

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
    String path = join(documentsDirectory.path, 'dailyfocus.db');

    // KRİTİK DÜZELTME: Veritabanını silen kod bloğu kaldırıldı!
    // Böylece veriler artık kalıcı olacak.

    return await openDatabase(
      path,
      version: 4,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Tasks tablosu
    await db.execute('''
      CREATE TABLE tasks(
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT,
        type TEXT NOT NULL,
        priority INTEGER DEFAULT 3,
        isCompleted INTEGER DEFAULT 0,
        isMandatory INTEGER DEFAULT 0,
        createdAt TEXT,
        deadline TEXT,
        timeRange TEXT,
        weeklyTarget INTEGER,
        weeklyProgress TEXT
      )
    ''');

    // Notes tablosu
    await db.execute('''
      CREATE TABLE notes(
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL,
        title TEXT,
        content TEXT,
        createdAt TEXT,
        updatedAt TEXT
      )
    ''');
  }

  // Yardımcı fonksiyon: Tarih nesnesini standart String'e çevirir (yyyy-MM-dd)
  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  // ============ GÖREVLER ============
  Future<List<TaskModel>> getTasks() async {
    final db = await database;
    final result = await db.query('tasks', orderBy: 'createdAt DESC');
    return result.map((json) => TaskModel.fromMap(json)).toList();
  }

  Future<List<TaskModel>> getTodayTasks() async {
    final db = await database;
    final todayStr = _formatDate(DateTime.now());

    final result = await db.query(
      'tasks',
      where: 'deadline = ?',
      whereArgs: [todayStr],
      orderBy: 'priority DESC',
    );
    return result.map((json) => TaskModel.fromMap(json)).toList();
  }

  Future<List<TaskModel>> getTasksByDate(DateTime date) async {
    final db = await database;
    final dateStr = _formatDate(date);

    final result = await db.query(
      'tasks',
      where: 'deadline = ?',
      whereArgs: [dateStr],
      orderBy: 'priority DESC',
    );
    return result.map((json) => TaskModel.fromMap(json)).toList();
  }

  Future<void> insertTask(TaskModel task) async {
    final db = await database;
    await db.insert('tasks', task.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateTask(TaskModel task) async {
    final db = await database;
    await db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<void> deleteTask(String id) async {
    final db = await database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  // ============ NOTLAR ============

  // DÜZELTME: insertNote artık 'title' parametresini de kabul ediyor ve kaydediyor.
  Future<void> insertNote({required String date, String? title, required String content}) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();

    // Daha güvenli bir ID üretimi için milisaniye yanına rastgele bir değer eklenebilir veya UUID kullanılabilir.
    final uniqueId = '${DateTime.now().millisecondsSinceEpoch}_${StackTrace.current.hashCode}';

    await db.insert(
      'notes',
      {
        'id': uniqueId,
        'date': date,
        'title': title,
        'content': content,
        'createdAt': now,
        'updatedAt': now,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateNote(String id, String? title, String content) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();

    await db.update(
      'notes',
      {
        'title': title,
        'content': content,
        'updatedAt': now,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> getAllNotes() async {
    final db = await database;
    return await db.query(
      'notes',
      orderBy: 'date DESC, createdAt DESC',
    );
  }

  Future<void> deleteNote(String id) async {
    final db = await database;
    await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> getNotesByDate(DateTime date) async {
    final db = await database;
    final dateStr = _formatDate(date);

    return await db.query(
      'notes',
      where: 'date = ?',
      whereArgs: [dateStr],
      orderBy: 'createdAt DESC',
    );
  }
}
