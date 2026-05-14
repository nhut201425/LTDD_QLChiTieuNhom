import 'package:app_ql_chi_tieu_nhom/models/nhom.dart';
import 'package:sqflite/sqflite.dart';
import '../database/db_helper.dart';

class NhomDBHelper {
  static final NhomDBHelper _instance = NhomDBHelper._internal();

  factory NhomDBHelper() {
    return _instance;
  }

  NhomDBHelper._internal();
  Future<Database> get database async => await DatabaseHelper().database;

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
      return Groups.fromMap(maps[i]);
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

  // Cập nhật ảnh nền và avatar nhóm
  Future<void> updateGroupImages(
    int groupId,
    String? backgroundPath,
    String? avatarPath,
  ) async {
    final db = await database;
    await db.update(
      'groups',
      {
        if (backgroundPath != null) 'backgroundPath': backgroundPath,
        if (avatarPath != null) 'avatarPath': avatarPath,
      },
      where: "id = ?",
      whereArgs: [groupId],
    );
  }

  // Xoá group
  Future<int> deleteGroup(int id) async {
    final db = await database;
    return await db.delete('groups', where: "id = ?", whereArgs: [id]);
  }

  // Lấy group theo ID
  Future<Groups?> getGroupsByID(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'groups', // Tên bảng
      where: 'id = ?', // Điều kiện lọc
      whereArgs: [id], // Giá trị truyền vào
    );

    if (maps.isNotEmpty) {
      return Groups.fromMap(maps.first);
    } else {
      return null; // Không tìm thấy nhóm
    }
  }

  Future<List<Groups>> getGroupsByUserID(int userId) async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.rawQuery(
      '''
    SELECT n.*
    FROM groups n
    JOIN ChiTietNhom ct ON ct.N_ID = n.id
    WHERE ct.U_ID = ?
  ''',
      [userId],
    );

    return result.map((e) => Groups.fromMap(e)).toList();
  }
<<<<<<< HEAD
=======

>>>>>>> 83330184000dffa4fa979d28eaa9e02413e06887
  Future<List<Groups>> getAllNhom() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('Groups');
    return maps.map((e) => Groups.fromMap(e)).toList();
  }
<<<<<<< HEAD
=======

  Future<void> removeUserFromGroup({
    required int groupId,
    required int userId,
  }) async {
    final db = await database;
    await db.delete(
      'ChiTietNhom',
      where: 'N_ID = ? AND U_ID = ?',
      whereArgs: [groupId, userId],
    );
  }
>>>>>>> 83330184000dffa4fa979d28eaa9e02413e06887
}
