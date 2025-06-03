import 'package:app_ql_chi_tieu_nhom/database/nhom_db_helper.dart';
import 'package:app_ql_chi_tieu_nhom/models/nhom.dart';
import 'package:app_ql_chi_tieu_nhom/provider/UserProvider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/db_helper.dart';

class GroupProvider extends ChangeNotifier {
  List<Groups> _groups = [];
  List<Groups> get groups => _groups;

  Future<void> loadGroups({required int userId}) async {
    final data = await NhomDBHelper().getGroupsByUserID(userId);
    _groups = data;
    notifyListeners();
  }

  Future<void> addGroup(Groups group, {required int userId}) async {
    await DatabaseHelper().insertGroup(group);
    await loadGroups(userId: userId);
  }

  Future<void> deleteGroup(int id, {required int userId}) async {
    await DatabaseHelper().deleteGroup(id);
    await loadGroups(userId: userId);
  }

  Future<void> updateGroup(Groups group, {required int userId}) async {
    await DatabaseHelper().updateGroup(group);
    await loadGroups(userId: userId);
  }
}
