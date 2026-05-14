import 'package:sqflite/sqflite.dart';
import '../database/db_helper.dart';
import '../models/chitietnhom.dart';

class ChiTietNhomDBHelper {
  static final ChiTietNhomDBHelper _instance = ChiTietNhomDBHelper._internal();
  factory ChiTietNhomDBHelper() => _instance;
  ChiTietNhomDBHelper._internal();

  Future<Database> get database async => await DatabaseHelper().database;

  Future<int> insertThanhVien(ChiTietNhom tv) async {
    final db = await database;
    return await db.insert(
      'ChiTietNhom',
      tv.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ChiTietNhom>> getAllThanhVien() async {
    final db = await database;
    final maps = await db.query('ChiTietNhom');
    return maps.map((e) => ChiTietNhom.fromMap(e)).toList();
  }

  Future<List<ChiTietNhom>> getThanhVienByNhom(int nhomID) async {
    final db = await database;
    final maps = await db.query(
      'ChiTietNhom',
      where: 'N_ID = ?',
      whereArgs: [nhomID],
    );
    return maps.map((e) => ChiTietNhom.fromMap(e)).toList();
  }

  Future<int> deleteThanhVien(int uID, int nID) async {
    final db = await database;
    return await db.delete(
      'ChiTietNhom',
      where: 'U_ID = ? AND N_ID = ?',
      whereArgs: [uID, nID],
    );
  }

  Future<int> deleteAllThanhVien() async {
    final db = await database;
    return await db.delete('ChiTietNhom');
  }

  // Thêm phương thức xóa chi tiết nhóm theo id
  Future<int> deleteChiTietNhom(int id) async {
    final db = await database;
    return await db.delete('ChiTietNhom', where: 'id = ?', whereArgs: [id]);
  }
}
