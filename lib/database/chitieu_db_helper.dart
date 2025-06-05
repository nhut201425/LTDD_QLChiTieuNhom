import 'package:sqflite/sqflite.dart';
import '../database/db_helper.dart';
import '../models/chitieu.dart';

class ChiTieuDBHelper {
  static final ChiTieuDBHelper _instance = ChiTieuDBHelper._internal();
  factory ChiTieuDBHelper() => _instance;
  ChiTieuDBHelper._internal();

  Future<Database> get database async => await DatabaseHelper().database;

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
    return await db.delete('ChiTieu', where: 'ID_ChiTieu = ?', whereArgs: [id]);
  }

  Future<int> deleteAllChiTieu() async {
    final db = await database;
    return await db.delete('ChiTieu');
  }
  Future<List<ChiTieu>> getChiTieuByGroupId(int groupId) async {
  final db = await database;
  final List<Map<String, dynamic>> maps = await db.query(
    'ChiTieu',
    where: 'ID_Nhom = ?',
    whereArgs: [groupId],
  );

  return List.generate(maps.length, (i) {
    return ChiTieu.fromMap(maps[i]);
  });
}

  Future<ChiTieu?> getChiTieuById(int id) async {
    final db = await database;

    final maps = await db.query(
      'ChiTieu',
      where: 'ID_ChiTieu = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return ChiTieu.fromMap(maps.first);
    } else {
      return null;
    }
  }
}
