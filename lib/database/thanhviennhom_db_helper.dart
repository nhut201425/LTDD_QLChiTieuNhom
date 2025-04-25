import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/thanhviennhom.dart';

class ThanhVienNhomDBHelper {
  static final ThanhVienNhomDBHelper _instance = ThanhVienNhomDBHelper._internal();
  factory ThanhVienNhomDBHelper() => _instance;
  ThanhVienNhomDBHelper._internal();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    return await _initDB();
  }

  Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'app_ql_group.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ThanhVienNhom (
        U_ID INTEGER,
        N_ID INTEGER,
        VaiTro TEXT,
        NgayThamGia TEXT,
        PRIMARY KEY (U_ID, N_ID)
      )
    ''');
  }

  Future<int> insertThanhVien(ThanhVienNhom tv) async {
    final db = await database;
    return await db.insert('ThanhVienNhom', tv.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<ThanhVienNhom>> getAllThanhVien() async {
    final db = await database;
    final maps = await db.query('ThanhVienNhom');
    return maps.map((e) => ThanhVienNhom.fromMap(e)).toList();
  }

  Future<List<ThanhVienNhom>> getThanhVienByNhom(int nhomID) async {
    final db = await database;
    final maps = await db.query(
      'ThanhVienNhom',
      where: 'N_ID = ?',
      whereArgs: [nhomID],
    );
    return maps.map((e) => ThanhVienNhom.fromMap(e)).toList();
  }

  Future<int> deleteThanhVien(int uID, int nID) async {
    final db = await database;
    return await db.delete(
      'ThanhVienNhom',
      where: 'U_ID = ? AND N_ID = ?',
      whereArgs: [uID, nID],
    );
  }

  Future<int> deleteAllThanhVien() async {
    final db = await database;
    return await db.delete('ThanhVienNhom');
  }
}
