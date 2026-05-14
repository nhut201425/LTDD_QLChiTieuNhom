import 'package:sqflite/sqflite.dart';
import '../database/db_helper.dart';
import '../models/chitietchitieu.dart';

class ChiTietChiTieuDBHelper {
  static final ChiTietChiTieuDBHelper _instance =
      ChiTietChiTieuDBHelper._internal();
  factory ChiTietChiTieuDBHelper() => _instance;
  ChiTietChiTieuDBHelper._internal();

  Future<Database> get database async => await DatabaseHelper().database;

  Future<int> insertChiTiet(ChiTietChiTieu ct) async {
    final db = await database;
    return await db.insert(
      'ChiTietChiTieu',
      ct.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ChiTietChiTieu>> getChiTietByChiTieuId(int idChiTieu) async {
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

  Future<List<ChiTietChiTieu>> getChiTietChiTieuByChiTieuId(
    int chiTieuId,
  ) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'ChiTietChiTieu',
      where: 'ID_ChiTieu = ?',
      whereArgs: [chiTieuId],
    );

    return List.generate(maps.length, (i) {
      return ChiTietChiTieu.fromMap(maps[i]);
    });
  }
  // ✅ Thêm hàm lấy tất cả chi tiết chi tiêu
  Future<List<ChiTietChiTieu>> getAllChiTiet() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('ChiTietChiTieu');
    return maps.map((e) => ChiTietChiTieu.fromMap(e)).toList();
  }

  // ✅ Thêm hàm cập nhật trạng thái chi tiết chi tiêu
  Future<int> updateChiTiet(ChiTietChiTieu ct) async {
    final db = await database;
    return await db.update(
      'ChiTietChiTieu',
      ct.toMap(),
      where: 'ID_ChiTieu = ? AND U_ID = ?',
      whereArgs: [ct.idChiTieu, ct.uId],
    );
  }
}
