import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/chitietchitieu.dart';

class ChiTietChiTieuDBHelper {
  static final ChiTietChiTieuDBHelper _instance = ChiTietChiTieuDBHelper._internal();
  factory ChiTietChiTieuDBHelper() => _instance;
  ChiTietChiTieuDBHelper._internal();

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
      CREATE TABLE ChiTietChiTieu (
        ID_ChiTieu INTEGER,
        U_ID INTEGER,
        HeSoThanhToan REAL,
        SoTienPhaiTra REAL,
        TrangThai TEXT,
        PRIMARY KEY (ID_ChiTieu, U_ID),
      )
    ''');
  }

  Future<int> insertChiTiet(ChiTietChiTieu ct) async {
    final db = await database;
    return await db.insert('ChiTietChiTieu', ct.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<ChiTietChiTieu>> getChiTietByChiTieu(int idChiTieu) async {
    final db = await database;
    final maps = await db.query(
      'ChiTietChiTieu',
      where: 'ID_ChiTieu = ?',
      whereArgs: [idChiTieu],
    );
    return maps.map((e) => ChiTietChiTieu.fromMap(e)).toList();
  }

  Future<int> deleteChiTiet(int idChiTieu, int uId) async {
    final db = await database;
    return await db.delete(
      'ChiTietChiTieu',
      where: 'ID_ChiTieu = ? AND U_ID = ?',
      whereArgs: [idChiTieu, uId],
    );
  }

  Future<int> deleteAllChiTiet() async {
    final db = await database;
    return await db.delete('ChiTietChiTieu');
  }
}
