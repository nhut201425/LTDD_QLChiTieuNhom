import 'package:app_ql_chi_tieu_nhom/models/nhom.dart';
import 'package:flutter/material.dart';
import '../database/db_helper.dart';

class GroupProvider extends ChangeNotifier {
  List<Groups> _groups = [];
  List<Groups> get groups => _groups;

  Future<void> loadGroups() async {
    _groups = await DatabaseHelper().getGroups();
    notifyListeners(); // Cập nhật UI
  }

  Future<void> addGroup(Groups group) async {
    await DatabaseHelper().insertGroup(group);
    loadGroups();
  }

  Future<void> deleteGroup(int id) async {
    await DatabaseHelper().deleteGroup(id);
    await loadGroups();
  }

  Future<void> updateGroup(Groups group) async {
    await DatabaseHelper().updateGroup(group);
    loadGroups();
  }
}
