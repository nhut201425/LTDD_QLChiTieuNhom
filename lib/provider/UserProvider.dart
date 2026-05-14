import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_ql_chi_tieu_nhom/models/nguoidung.dart';
import 'package:app_ql_chi_tieu_nhom/database/db_helper.dart';
import 'package:app_ql_chi_tieu_nhom/database/nguoidung_db_helper.dart';

class UserProvider extends ChangeNotifier {
  NguoiDung? _currentUser;
  List<NguoiDung> _users = [];

  NguoiDung? get currentUser => _currentUser;
  List<NguoiDung> get users => _users;

  // Đặt user hiện tại
  void setUser(NguoiDung? user) {
    _currentUser = user;
    notifyListeners();
  }

  // Xoá user hiện tại (đăng xuất)
  void clearUser() {
    _currentUser = null;
    notifyListeners();
  }

  // Thêm user mới
  Future<int> addUser(NguoiDung user) async {
  final db = await DatabaseHelper().database; // Giả sử bạn đã có hàm get DB
  int id = await db.insert('NguoiDung', user.toMap());
  user.id = id; // Gán ID vào model nếu cần
  _users.add(user);
  notifyListeners();
  return id;
}
  // Kiểm tra email đã tồn tại chưa
  bool isEmailTaken(String email) {
    return _users.any((user) => user.email == email);
  }

  // Đăng nhập
  bool login(String email, String password) {
  final matchingUsers = _users.where((u) => u.email == email && u.matKhau == password);
  if (matchingUsers.isNotEmpty) {
    _currentUser = matchingUsers.first;
    notifyListeners();
    return true;
  }
  return false;
}


  // Lưu danh sách user vào SharedPreferences
  Future<void> saveUsersToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> userJsonList = _users.map((u) => json.encode(u.toJson())).toList();
    await prefs.setStringList('user_list', userJsonList);
  }

  // Load danh sách user từ SharedPreferences
  Future<void> loadUsersFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    List<String>? userJsonList = prefs.getStringList('user_list');
    if (userJsonList != null) {
      _users = userJsonList.map((e) => NguoiDung.fromJson(json.decode(e))).toList();
      notifyListeners();
    }
  }
  Future<void> loadUserById(int id) async {
    final user = await NguoiDungDBHelper().getNguoiDungById(id);
    if (user != null) {
      _currentUser = user;
      notifyListeners();
    }
  }
  NguoiDung? getUserByEmail(String email) {
  try {
    return _users.firstWhere((user) => user.email == email);
  } catch (e) {
    return null;
  }
}

}
