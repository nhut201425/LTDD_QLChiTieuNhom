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
  Future<NguoiDung?> getNguoiDungTheoID(int id) async {
  final db = await database;
  final result = await db.query('NguoiDung', where: 'id = ?', whereArgs: [id]);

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

  Future<List<NguoiDung>> getMembersByGroup(int nhomId) async {
    final db = await database;

    final List<Map<String, dynamic>> maps = await db.rawQuery(
      '''
    SELECT NguoiDung.*
    FROM NguoiDung
    INNER JOIN ChiTietNhom
    ON NguoiDung.id = ChiTietNhom.U_ID
    WHERE ChiTietNhom.N_ID = ?

  ''',
      [nhomId],
    );
    return maps.map((map) => NguoiDung.fromMap(map)).toList();
  }

  Future<String> getTenNguoiDungById(int id) async {
    final db = await database;
    final result = await db.query(
      'NguoiDung',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isNotEmpty) {
      return result.first['HoTen'] as String;
    }
    return 'Không rõ';
  }

Future<int?> layIdNguoiDungTheoTen(String username) async {
  final db = await database;

  // Truy vấn lấy id của người dùng có HoTen khớp với username
  var result = await db.rawQuery(
    '''
    SELECT id FROM NguoiDung WHERE HoTen = ? LIMIT 1
    ''',
    [username],
  );

  // Nếu có kết quả thì trả về id, còn không thì trả null
  return result.isNotEmpty ? result.first['id'] as int : null;
}
}
