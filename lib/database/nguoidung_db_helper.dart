import 'package:sqflite/sqflite.dart';
import '../database/db_helper.dart';
import '../models/nguoidung.dart';

class NguoiDungDBHelper {
  static final NguoiDungDBHelper _instance = NguoiDungDBHelper._internal();
  factory NguoiDungDBHelper() => _instance;
  NguoiDungDBHelper._internal();

  Future<Database> get database async => await DatabaseHelper().database;

  // Thêm người dùng mới
  Future<int> insertNguoiDung(NguoiDung nguoiDung) async {
    final db = await database;
    return await db.insert('NguoiDung', nguoiDung.toMap());
  }

  // Lấy tất cả người dùng
  Future<List<NguoiDung>> getNguoiDungs() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('NguoiDung');
    return maps.map((map) => NguoiDung.fromMap(map)).toList();
  }

  // Lấy người dùng theo email
  Future<NguoiDung?> getNguoiDungByEmail(String email) async {
    final db = await database;
    final result = await db.query(
      'NguoiDung',
      where: 'Email = ?',
      whereArgs: [email],
    );
    if (result.isNotEmpty) {
      return NguoiDung.fromMap(result.first);
    }
    return null;
  }

  // Cập nhật người dùng
  Future<int> updateNguoiDung(NguoiDung nguoiDung) async {
    final db = await database;
    return await db.update(
      'NguoiDung',
      nguoiDung.toMap(),
      where: 'id = ?',
      whereArgs: [nguoiDung.id],
    );
  }

  // Xoá người dùng
  Future<int> deleteNguoiDung(int id) async {
    final db = await database;
    return await db.delete('NguoiDung', where: 'id = ?', whereArgs: [id]);
  }

  // Lấy người dùng theo ID
  Future<NguoiDung?> getNguoiDungById(int id) async {
    final db = await database;
    final result = await db.query(
      'NguoiDung',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isNotEmpty) {
      return NguoiDung.fromMap(result.first);
    }
    return null;
  }

  // Xoá toàn bộ người dùng
  Future<int> deleteAllNguoiDung() async {
    final db = await database;
    return await db.delete('NguoiDung');
  }
}
