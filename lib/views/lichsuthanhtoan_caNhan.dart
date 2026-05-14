import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/nguoidung.dart';
import '../models/chitietchitieu.dart';
import '../models/chitieu.dart';
import '../database/chitietchitieu_db_helper.dart';
import '../database/chitieu_db_helper.dart';
import '../database/nhom_db_helper.dart';

class PaymentHistoryScreen extends StatefulWidget {
  final NguoiDung nguoiDung;

  const PaymentHistoryScreen({super.key, required this.nguoiDung});

  @override
  State<PaymentHistoryScreen> createState() => _LichSuThanhToanCaNhanScreenState();
}

class _LichSuThanhToanCaNhanScreenState extends State<PaymentHistoryScreen> {
  final ChiTietChiTieuDBHelper _chiTietChiTieuDB = ChiTietChiTieuDBHelper();
  final ChiTieuDBHelper _chiTieuDB = ChiTieuDBHelper();
  final NhomDBHelper _nhomDBHelper = NhomDBHelper();

  final NumberFormat _currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: '', decimalDigits: 0);
  List<Map<String, dynamic>> _lichSu = [];

  @override
  void initState() {
    super.initState();
    _loadLichSu();
  }

  Future<void> _loadLichSu() async {
    final allChiTiet = await _chiTietChiTieuDB.getAllChiTiet();
    final allChiTieu = await _chiTieuDB.getAllChiTieu();
    final allNhom = await _nhomDBHelper.getAllNhom();

    Map<int, String> tenNhomMap = { for (var n in allNhom) n.id!: n.name };

    List<Map<String, dynamic>> result = [];

    for (var ct in allChiTiet) {
      if (ct.uId == widget.nguoiDung.id && ct.trangThai == 'Đã thanh toán') {
        final ctObj = allChiTieu.firstWhere((c) => c.id == ct.idChiTieu, orElse: () => ChiTieu(nhomID: 0, soTien: 0, moTa: '', ngayChi: '', nguoiThanhToan: 0));
        result.add({
          'tenNhom': tenNhomMap[ctObj.nhomID] ?? 'Nhóm ${ctObj.nhomID}',
          'moTa': ctObj.moTa,
          'ngay': ctObj.ngayChi,
          'soTien': ctObj.soTien,
        });
      }
    }

    result.sort((a, b) => b['ngay'].compareTo(a['ngay'])); // Mới nhất lên đầu

    setState(() {
      _lichSu = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Lịch sử thanh toán cá nhân")),
      body: _lichSu.isEmpty
          ? const Center(child: Text("Chưa có khoản thanh toán nào."))
          : ListView.builder(
              itemCount: _lichSu.length,
              itemBuilder: (context, index) {
                final item = _lichSu[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    title: Text(item['moTa']),
                    subtitle: Text("${item['tenNhom']} • ${DateFormat('dd/MM/yyyy – HH:mm').format(DateTime.parse(item['ngay']))}"),
                    trailing: Text(
                      "${_currencyFormat.format(item['soTien'])} VNĐ",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
