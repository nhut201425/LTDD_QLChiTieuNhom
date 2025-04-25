import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/chitieu.dart';

class ChiTieuDBHelper {
  static final ChiTieuDBHelper _instance = ChiTieuDBHelper._internal();
  factory ChiTieuDBHelper() => _instance;
  ChiTieuDBHelper._internal();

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
      CREATE TABLE ChiTieu (
        ID_ChiTieu INTEGER PRIMARY KEY AUTOINCREMENT,
        ID_Nhom INTEGER,
        NguoiThanhToan INTEGER,
        SoTien REAL,
        MoTa TEXT,
        NgayChi TEXT
      )
    ''');
  }

  Future<int> insertChiTieu(ChiTieu ct) async {
    final db = await database;
    return await db.insert('ChiTieu', ct.toMap());
  }

  Future<List<ChiTieu>> getAllChiTieu() async {
    final db = await database;
    final maps = await db.query('ChiTieu');
    return maps.map((e) => ChiTieu.fromMap(e)).toList();
  }

  Future<List<ChiTieu>> getChiTieuByNhom(int nhomID) async {
    final db = await database;
    final maps = await db.query(
      'ChiTieu',
      where: 'ID_Nhom = ?',
      whereArgs: [nhomID],
    );
    return maps.map((e) => ChiTieu.fromMap(e)).toList();
  }

  Future<int> deleteChiTieu(int id) async {
    final db = await database;
    return await db.delete(
      'ChiTieu',
      where: 'ID_ChiTieu = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteAllChiTieu() async {
    final db = await database;
    return await db.delete('ChiTieu');
  }
}
