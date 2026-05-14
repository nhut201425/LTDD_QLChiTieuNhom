import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/nguoidung.dart';
import '../models/chitieu.dart';
import '../models/chitietchitieu.dart';
import 'lichsuthanhtoan_caNhan.dart';

import '../models/nhom.dart';
import '../database/nhom_db_helper.dart';

import '../database/chitieu_db_helper.dart';
import '../database/chitietchitieu_db_helper.dart';

final NhomDBHelper _nhomDBHelper = NhomDBHelper();
Map<int, String> _tenNhomMap = {}; // Ánh xạ groupID -> tên nhóm

class PaymentScreen extends StatefulWidget {
  final NguoiDung nguoiDung;

  const PaymentScreen({super.key, required this.nguoiDung});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final TextEditingController _descriptionController = TextEditingController();
  final ChiTieuDBHelper _chiTieuDB = ChiTieuDBHelper();
  final ChiTietChiTieuDBHelper _chiTietChiTieuDB = ChiTietChiTieuDBHelper();
  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'vi_VN',
    symbol: '',
    decimalDigits: 0,
  );

  Map<int, double> _noTheoNhom = {}; // groupID -> số tiền nợ
  int? _selectedGroupId;
  String _selectedPaymentMethod = 'Thẻ tín dụng';

  @override
  void initState() {
    super.initState();
    _fetchSoTienDangNo();
  }

  Future<void> _fetchSoTienDangNo() async {
  final allChiTiet = await _chiTietChiTieuDB.getAllChiTiet();
  final allChiTieu = await _chiTieuDB.getAllChiTieu();
  final allNhom = await _nhomDBHelper.getAllNhom(); // Lấy danh sách nhóm từ DB

Map<int, String> tenNhomMap = {
  for (var nhom in allNhom) nhom.id!: nhom.name,
};


  Map<int, double> debtPerGroup = {};

  for (var ct in allChiTiet) {
    if (ct.uId == widget.nguoiDung.id && ct.trangThai != 'Đã thanh toán') {
      final chiTieu = allChiTieu.firstWhere((ctItem) => ctItem.id == ct.idChiTieu, orElse: () => ChiTieu(nhomID: 0, soTien: 0, moTa: '', ngayChi: '', nguoiThanhToan: 0));
      debtPerGroup.update(chiTieu.nhomID, (value) => value + ct.soTienPhaiTra, ifAbsent: () => ct.soTienPhaiTra);
    }
  }

  setState(() {
  _noTheoNhom = debtPerGroup;
  _tenNhomMap = tenNhomMap;
  if (_noTheoNhom.isNotEmpty) {
    _selectedGroupId ??= _noTheoNhom.keys.first;
  }
});

}


  Future<void> _savePersonalExpense() async {
    if (_selectedGroupId == null || !_noTheoNhom.containsKey(_selectedGroupId)) return;

    final amount = _noTheoNhom[_selectedGroupId] ?? 0;
    final description = _descriptionController.text.trim();

    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Không có khoản nợ nào để thanh toán")),
      );
      return;
    }

    final chiTieuId = await _chiTieuDB.insertChiTieu(
      ChiTieu(
        nhomID: _selectedGroupId!,
        soTien: amount,
        moTa: description.isEmpty
            ? 'Thanh toán nợ nhóm ($_selectedPaymentMethod)'
            : '$description ($_selectedPaymentMethod)',
        ngayChi: DateTime.now().toIso8601String(),
        nguoiThanhToan: widget.nguoiDung.id,
      ),
    );

    await _chiTietChiTieuDB.insertChiTiet(
      ChiTietChiTieu(
        idChiTieu: chiTieuId,
        uId: widget.nguoiDung.id!,
        heSoThanhToan: 1,
        soTienPhaiTra: 0,
        trangThai: 'Đã thanh toán',
      ),
    );

    final allChiTiet = await _chiTietChiTieuDB.getAllChiTiet();
    final allChiTieu = await _chiTieuDB.getAllChiTieu();

    for (var ct in allChiTiet) {
      if (ct.uId == widget.nguoiDung.id && ct.trangThai != 'Đã thanh toán') {
        final chiTieu = allChiTieu.firstWhere((c) => c.id == ct.idChiTieu, orElse: () => ChiTieu(nhomID: -1, soTien: 0, moTa: '', ngayChi: '', nguoiThanhToan: 0));
        if (chiTieu.nhomID == _selectedGroupId) {
          ct.trangThai = 'Đã thanh toán';
          await _chiTietChiTieuDB.updateChiTiet(ct);
        }
      }
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Đã thanh toán nợ"),
        content: Text("Số tiền: ${_currencyFormat.format(amount)} VNĐ\nPhương thức: $_selectedPaymentMethod"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _descriptionController.clear();
              _fetchSoTienDangNo();
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Thanh toán cá nhân")),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('image/background.png'),
            fit: BoxFit.cover,
          ),
        ),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Chọn nhóm để thanh toán:", style: TextStyle(fontSize: 18)),
            const SizedBox(height: 10),
            DropdownButton<int>(
  isExpanded: true,
  value: _noTheoNhom.containsKey(_selectedGroupId) ? _selectedGroupId : null,
  hint: const Text("Chọn nhóm"),
  items: _noTheoNhom.entries.map((entry) {
    final tenNhom = _tenNhomMap[entry.key] ?? 'Nhóm ${entry.key}';
    return DropdownMenuItem<int>(
      value: entry.key,
      child: Text("$tenNhom - Nợ: ${_currencyFormat.format(entry.value)} VNĐ"),
    );
  }).toList(),
  onChanged: (value) {
    setState(() {
      _selectedGroupId = value;
    });
  },
),


            const SizedBox(height: 20),
            const Text("Phương thức thanh toán:", style: TextStyle(fontSize: 18)),
            const SizedBox(height: 10),
            DropdownButton<String>(
              isExpanded: true,
              value: _selectedPaymentMethod,
              items: const [
                DropdownMenuItem(value: 'Thẻ tín dụng', child: Text("Thẻ tín dụng")),
                DropdownMenuItem(value: 'Ví điện tử', child: Text("Ví điện tử")),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedPaymentMethod = value!;
                });
              },
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: "Mô tả (tuỳ chọn)"),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _savePersonalExpense,
              child: const Text("Thanh toán khoản nợ"),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PaymentHistoryScreen(
                      nguoiDung: widget.nguoiDung,
                    ),
                  ),
                );
              },
              child: const Text(
                "Xem lịch sử thanh toán",
                style: TextStyle(
                  decoration: TextDecoration.underline,
                  color: Colors.blue,
                ),
              ),
            ),

          ],
          
        ),
      ),
    );
  }
}
