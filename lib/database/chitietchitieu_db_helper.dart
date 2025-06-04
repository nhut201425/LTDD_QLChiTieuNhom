import 'package:app_ql_chi_tieu_nhom/models/debt.dart';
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

  Future<List<ChiTietChiTieu>> getChiTietByChiTieus() async {
    final db = await database;
    final maps = await db.query('ChiTietChiTieu');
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

  Future<List<Debt>> getKhoanNoCuaNguoiDung(int userId) async {
    final db = await database;
    final result = await db.rawQuery(
      '''
    SELECT 
      ctt.ID_ChiTieu,
      ctt.U_ID,
      ctt.SoTienPhaiTra,
      ctt.TrangThai,
      ct.MoTa,
      ct.NgayChi
    FROM ChiTietChiTieu ctt
    JOIN ChiTieu ct ON ct.ID_ChiTieu = ctt.ID_ChiTieu
    WHERE ctt.U_ID = ?
  ''',
      [userId],
    );

    return result.map((row) => Debt.fromMap(row)).toList();
  }

  Future<void> updateTrangThai(
    int userId,
    int chiTieuId,
    String trangThai,
  ) async {
    final db = await database;
    await db.update(
      'ChiTietChiTieu',
      {'trangThai': trangThai},
      where: 'U_ID = ? AND ID_ChiTieu = ?',
      whereArgs: [userId, chiTieuId],
    );
  }

  Future<List<Debt>> getDebtsByChiTieuId(int idChiTieu) async {
    final db = await database;
    final result = await db.rawQuery(
      '''
    SELECT 
      ctt.ID_ChiTieu,
      ctt.U_ID,
      ctt.SoTienPhaiTra,
      ctt.TrangThai,
      ct.MoTa,
      ct.NgayChi
    FROM ChiTietChiTieu ctt
    JOIN ChiTieu ct ON ct.ID_ChiTieu = ctt.ID_ChiTieu
    WHERE ctt.ID_ChiTieu = ?
  ''',
      [idChiTieu],
    );

    return result.map((row) => Debt.fromMap(row)).toList();
  }

  //  Thêm hàm lấy tất cả chi tiết chi tiêu
  Future<List<ChiTietChiTieu>> getAllChiTiet() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('ChiTietChiTieu');
    return maps.map((e) => ChiTietChiTieu.fromMap(e)).toList();
  }

  //  Thêm hàm cập nhật trạng thái chi tiết chi tiêu
  Future<int> updateChiTiet(ChiTietChiTieu ct) async {
    final db = await database;
    return await db.update(
      'ChiTietChiTieu',
      ct.toMap(),
      where: 'ID_ChiTieu = ? AND U_ID = ?',
      whereArgs: [ct.idChiTieu, ct.uId],
    );
  }

  Future<List<ChiTietChiTieu>> getChiTietByUserId(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'ChiTietChiTieu',
      where: 'U_ID = ?',
      whereArgs: [id],
    );
    return await List.generate(maps.length, (i) {
      return ChiTietChiTieu.fromMap(maps[i]);
    });
  }
}
