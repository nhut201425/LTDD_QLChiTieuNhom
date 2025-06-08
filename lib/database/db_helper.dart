import 'package:app_ql_chi_tieu_nhom/models/nhom.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:app_ql_chi_tieu_nhom/views/lichsuthanhtoan_nhom.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'app_ql_group.db');
    return await openDatabase(
      path,
      version: 3,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE groups(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            avatarPath TEXT,
            backgroundPath TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE NguoiDung (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            HoTen TEXT,
            Email TEXT,
            MatKhau TEXT,
            SoTaiKhoan TEXT,
            NganHang TEXT,
            Avatar TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE ChiTietNhom (
            U_ID INTEGER,
            N_ID INTEGER,
            VaiTro TEXT,
            NgayThamGia TEXT,
            PRIMARY KEY (U_ID, N_ID)
          )
        ''');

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

        await db.execute('''
          CREATE TABLE ChiTietChiTieu (
            ID_ChiTieu INTEGER,
            U_ID INTEGER,
            HeSoThanhToan REAL,
            SoTienPhaiTra REAL,
            TrangThai TEXT,
            PRIMARY KEY (ID_ChiTieu, U_ID)
          )
        ''');
      },
    );
  }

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

  // Xoá group
  Future<int> deleteGroup(int id) async {
    final db = await database;
    return await db.delete('groups', where: "id = ?", whereArgs: [id]);
  }

  Future<double> getSoTienNoCaNhan(int userId) async {
    final db = await database;
    final result = await db.rawQuery(
      '''
      SELECT SUM(SoTienPhaiTra) as tongNo
      FROM ChiTietChiTieu
      WHERE U_ID = ? AND TrangThai = 'chưa thanh toán'
      ''',
      [userId],
    );

    return result.first['tongNo'] != null
        ? (result.first['tongNo'] as num).toDouble()
        : 0.0;
  }

  Future<void> thanhToanChoNguoiDung(int userId) async {
    final db = await database;
    await db.update(
      'ChiTietChiTieu',
      {'TrangThai': 'Đã thanh toán'},
      where: 'U_ID = ? AND TrangThai = ?',
      whereArgs: [userId, 'chưa thanh toán'],
    );
  }

  //hiển thị lịch sử thanh toán gần nhất
  Future<List<LSThanhToanNguoiDung>> getLSThanhToanNhomByID(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      '''
    SELECT 
      gr.id AS MaNhom,
      ct.ID_ChiTieu AS MaCT,
      gr.name AS TenNhom,
      ct.NgayChi AS NgayTaoChiTieu,
      ct.SoTien AS SoTien,
      ct.MoTa AS MoTa,
      CASE
        WHEN COUNT(*) = SUM(CASE WHEN ctt.TrangThai = 'Đã thanh toán' THEN 1 ELSE 0 END)
        THEN 1 ELSE 0
      END AS TrangThai
    FROM ChiTieu ct
    JOIN groups gr ON gr.id = ct.ID_Nhom
    JOIN ChiTietChiTieu ctt ON ctt.ID_ChiTieu = ct.ID_ChiTieu
    WHERE gr.id = ?
    GROUP BY ct.ID_ChiTieu
    ORDER BY ct.NgayChi DESC
    LIMIT 2
    ''',
      [id],
    );

    return maps.map((e) => LSThanhToanNguoiDung.fromMap(e)).toList();
  }

  //hiển thị tất cả lịch sử thanh toán
  Future<List<LSThanhToanNguoiDung>> getAllLSThanhToanNhomByID(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      '''
    SELECT 
      gr.id AS MaNhom,
      ct.ID_ChiTieu AS MaCT,
      gr.name AS TenNhom,
      ct.NgayChi AS NgayTaoChiTieu,
      ct.SoTien AS SoTien,
      ct.MoTa AS MoTa,
      CASE
        WHEN COUNT(*) = SUM(CASE WHEN ctt.TrangThai = 'Đã thanh toán' THEN 1 ELSE 0 END)
        THEN 1 ELSE 0
      END AS TrangThai
    FROM ChiTieu ct
    JOIN groups gr ON gr.id = ct.ID_Nhom
    JOIN ChiTietChiTieu ctt ON ctt.ID_ChiTieu = ct.ID_ChiTieu
    WHERE gr.id = ?
    GROUP BY ct.ID_ChiTieu
    ORDER BY ct.NgayChi DESC
    ''',
      [id],
    );

    return maps.map((e) => LSThanhToanNguoiDung.fromMap(e)).toList();
  }

  Future<List<ChiTietThanhToan>> getChiTietThanhToanByID(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      '''
    SELECT 
    ng.HoTen AS ten,
    ctt.heSoThanhToan AS heSo,
    ctt.SoTienPhaiTra AS soTien
    FROM ChiTietChiTieu ctt
    JOIN NguoiDung ng
    ON ng.id = ctt.U_ID
    WHERE ctt.ID_ChiTieu = ?
  ''',
      [id],
    );

    return maps.map((e) => ChiTietThanhToan.fromMap(e)).toList();
  }

  Future<int> countKhoanNoCuaNguoiDung(int userId) async {
  final db = await database;
  final result = await db.rawQuery(
    '''
    SELECT COUNT(*) FROM ChiTietChiTieu
    WHERE U_ID = ? AND TrangThai = 'Chưa thanh toán'
    ''',
    [userId],
  );
  return Sqflite.firstIntValue(result) ?? 0;
}
}
