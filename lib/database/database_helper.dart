import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  // Use one database instance throughout the app
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  // Get the database
  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  // Open or create the database
  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();

    final path = join(databasePath, 'campusflow.db');

    return await openDatabase(path, version: 1, onCreate: _createDatabase);
  }

  // Create assignments table
  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE assignments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        course TEXT NOT NULL,
        description TEXT NOT NULL,
        dueDate TEXT NOT NULL,
        priority TEXT NOT NULL,
        isCompleted INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  // CREATE: Save a new assignment
  Future<int> insertAssignment(Map<String, dynamic> assignment) async {
    final db = await database;

    return await db.insert('assignments', assignment);
  }

  // READ: Get all saved assignments
  Future<List<Map<String, dynamic>>> getAssignments() async {
    final db = await database;

    return await db.query('assignments', orderBy: 'dueDate ASC');
  }

  // READ: Get one assignment by ID
  Future<Map<String, dynamic>?> getAssignmentById(int id) async {
    final db = await database;

    final results = await db.query(
      'assignments',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (results.isNotEmpty) {
      return results.first;
    }

    return null;
  }

  // UPDATE: Modify an existing assignment
  Future<int> updateAssignment(
      int id,
      Map<String, dynamic> assignment,
      ) async {
    final db = await database;

    final values = Map<String, dynamic>.from(assignment);
    values.remove('id');

    return await db.update(
      'assignments',
      values,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // DELETE: Remove an assignment
  Future<int> deleteAssignment(int id) async {
    final db = await database;

    return await db.delete('assignments', where: 'id = ?', whereArgs: [id]);
  }

  // Close the database
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
