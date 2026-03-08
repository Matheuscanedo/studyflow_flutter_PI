// services/database_service.dart
import 'package:flutter/widgets.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/task.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;
  static bool _isInitialized = false;

  Future<Database> get database async {
    if (!_isInitialized) {
      await _initialize();
    }
    return _database!;
  }

  Future<void> _initialize() async {
    try {
      WidgetsFlutterBinding.ensureInitialized();
      
      final databasesPath = await getDatabasesPath();
      final path = join(databasesPath, 'studyflow.db');
      
      _database = await openDatabase(
        path,
        version: 1,
        onCreate: _createDatabase,
      );
      
      _isInitialized = true;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tasks(
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        type TEXT NOT NULL,
        discipline TEXT NOT NULL,
        status TEXT NOT NULL,
        date TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE disciplines(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE
      )
    ''');
  }

  Future<void> insertTask(Task task) async {
    final db = await database;
    await db.insert('tasks', task.toMap());
  }

  Future<List<Task>> getTasks() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('tasks');
    return List.generate(maps.length, (i) => Task.fromMap(maps[i]));
  }

  Future<void> updateTask(Task task) async {
    final db = await database;
    await db.update('tasks', task.toMap(), where: 'id = ?', whereArgs: [task.id]);
  }

  Future<void> deleteTask(String id) async {
    final db = await database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  // Discipline operations
  Future<void> insertDiscipline(String name) async {
    final db = await database;
    await db.insert('disciplines', {'name': name});
  }

  Future<List<String>> getDisciplines() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('disciplines');
    return maps.map((map) => map['name'] as String).toList();
  }

  Future<void> deleteDiscipline(String name) async {
    final db = await database;
    await db.delete('disciplines', where: 'name = ?', whereArgs: [name]);
  }
}