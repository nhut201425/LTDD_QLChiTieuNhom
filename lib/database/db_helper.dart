
import 'package:app_ql_chi_tieu_nhom/models/nhom.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'app_ql_group.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE groups(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL
          )
        ''');
      },
    );
  }

  // Thêm group
  Future<int> insertGroup(Groups group) async {
    final db = await database;
    return await db.insert(
      'groups',
      group.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Truy vấn danh sách group
  Future<List<Groups>> getGroups() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('groups');

    return List.generate(maps.length, (i) {
      return Groups(
        id: maps[i]['id'],
        name: maps[i]['name'],
      );
    });
  }

  // Cập nhật group
  Future<int> updateGroup(Groups group) async {
    final db = await database;
    return await db.update(
      'groups',
      group.toMap(),
      where: "id = ?",
      whereArgs: [group.id],
    );
  }

  // Xoá group
  Future<int> deleteGroup(int id) async {
    final db = await database;
    return await db.delete(
      'groups',
      where: "id = ?",
      whereArgs: [id],
    );
  }
}
