import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
<<<<<<< HEAD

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
=======
>>>>>>> 83330184000dffa4fa979d28eaa9e02413e06887

import '../models/nguoidung.dart';
import '../models/chitieu.dart';
import '../models/chitietchitieu.dart';
import '../models/debt.dart';
import 'lichsuthanhtoan_caNhan.dart';


import '../database/nhom_db_helper.dart';
import '../database/chitieu_db_helper.dart';
import '../database/chitietchitieu_db_helper.dart';


import 'package:provider/provider.dart';
import 'package:app_ql_chi_tieu_nhom/views/home.dart';
import 'package:app_ql_chi_tieu_nhom/provider/UserProvider.dart';
class PaymentScreen extends StatefulWidget {
  final NguoiDung nguoiDung;
  final Debt? selectedDebt;

  const PaymentScreen({
    Key? key,
    required this.nguoiDung,
    this.selectedDebt,
  }) : super(key: key);

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final TextEditingController _descriptionController = TextEditingController();
  final ChiTieuDBHelper _chiTieuDB = ChiTieuDBHelper();
  final ChiTietChiTieuDBHelper _chiTietChiTieuDB = ChiTietChiTieuDBHelper();
<<<<<<< HEAD
=======
  final NhomDBHelper _nhomDBHelper = NhomDBHelper();

>>>>>>> 83330184000dffa4fa979d28eaa9e02413e06887
  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'vi_VN',
    symbol: '',
    decimalDigits: 0,
  );

  Map<int, double> _noTheoNhom = {}; // groupID -> số tiền nợ
<<<<<<< HEAD
  int? _selectedGroupId;
  String _selectedPaymentMethod = 'Thẻ tín dụng';

=======
  Map<int, String> _tenNhomMap = {}; // groupID -> tên nhóm
  int? _selectedGroupId;
  String _selectedPaymentMethod = 'Thẻ tín dụng';
  int _selectedIndex = 2;
>>>>>>> 83330184000dffa4fa979d28eaa9e02413e06887
  @override
  void initState() {
    super.initState();
    _fetchSoTienDangNo();
  }
  void _onItemTapped(int index) {
    final currentUser = Provider.of<UserProvider>(context, listen: false).currentUser;

    if (index == 1) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const Home()),
      );
    } else if (index == 2 && currentUser != null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => PaymentScreen(nguoiDung: currentUser)),
      );
    }
    else if (index == 0) {
      // Tra cứu nợ
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => PaymentHistoryScreen()),
      );
    }

<<<<<<< HEAD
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

=======
    setState(() {
      _selectedIndex = index;
    });
  }

  Future<void> _fetchSoTienDangNo() async {
    final allChiTiet = await _chiTietChiTieuDB.getAllChiTiet();
    final allChiTieu = await _chiTieuDB.getAllChiTieu();
    final allNhom = await _nhomDBHelper.getAllNhom();

    Map<int, String> tenNhomMap = {
      for (var nhom in allNhom) nhom.id!: nhom.name,
    };

    Map<int, double> debtPerGroup = {};

    for (var ct in allChiTiet) {
      if (ct.uId == widget.nguoiDung.id && ct.trangThai != 'Đã thanh toán') {
        final chiTieu = allChiTieu.firstWhere(
          (ctItem) => ctItem.id == ct.idChiTieu,
          orElse: () => ChiTieu(nhomID: 0, soTien: 0, moTa: '', ngayChi: '', nguoiThanhToan: 0),
        );
        debtPerGroup.update(
          chiTieu.nhomID,
          (value) => value + ct.soTienPhaiTra,
          ifAbsent: () => ct.soTienPhaiTra,
        );
      }
    }
    

    setState(() {
      _noTheoNhom = debtPerGroup;
      _tenNhomMap = tenNhomMap;
      if (_noTheoNhom.isNotEmpty) {
        _selectedGroupId ??= _noTheoNhom.keys.first;
      }
    });
    if (widget.selectedDebt != null) {
  setState(() {
    _selectedGroupId = widget.selectedDebt!.idChiTieu;
  });
} else if (_noTheoNhom.isNotEmpty) {
  setState(() {
    _selectedGroupId ??= _noTheoNhom.keys.first;
  });
}

  }
>>>>>>> 83330184000dffa4fa979d28eaa9e02413e06887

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
<<<<<<< HEAD
        final chiTieu = allChiTieu.firstWhere((c) => c.id == ct.idChiTieu, orElse: () => ChiTieu(nhomID: -1, soTien: 0, moTa: '', ngayChi: '', nguoiThanhToan: 0));
=======
        final chiTieu = allChiTieu.firstWhere(
          (c) => c.id == ct.idChiTieu,
          orElse: () => ChiTieu(nhomID: -1, soTien: 0, moTa: '', ngayChi: '', nguoiThanhToan: 0),
        );
>>>>>>> 83330184000dffa4fa979d28eaa9e02413e06887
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

<<<<<<< HEAD
=======
  Future<void> _paySelectedDebt() async {
    final debt = widget.selectedDebt!;
    final allChiTiet = await _chiTietChiTieuDB.getAllChiTiet();

    final matchedCT = allChiTiet.firstWhere(
      (ct) => ct.uId == widget.nguoiDung.id && ct.idChiTieu == debt.idChiTieu,
      orElse: () => throw Exception("Không tìm thấy chi tiết chi tiêu phù hợp."),
    );

    final updatedCT = ChiTietChiTieu(
      idChiTieu: matchedCT.idChiTieu,
      uId: matchedCT.uId,
      heSoThanhToan: matchedCT.heSoThanhToan,
      soTienPhaiTra: matchedCT.soTienPhaiTra,
      trangThai: 'Đã thanh toán',
    );

    await _chiTietChiTieuDB.updateChiTiet(updatedCT);

    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đã thanh toán khoản nợ")));

    Navigator.pop(context);
  }

>>>>>>> 83330184000dffa4fa979d28eaa9e02413e06887
  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
<<<<<<< HEAD
=======
    if (widget.selectedDebt != null) {
      final debt = widget.selectedDebt!;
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
        Text(
          'Chi tiêu: ${debt.moTaChiTieu}',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(
          'Ngày chi: ${DateFormat('dd/MM/yyyy').format(DateTime.parse(debt.ngayChi))}',
          style: const TextStyle(fontSize: 16),
        ),
        Text(
          'Số tiền phải trả: ${debt.soTienPhaiTra.toStringAsFixed(0)} VND',
          style: const TextStyle(fontSize: 16, color: Colors.red),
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
          onPressed: _paySelectedDebt,
          child: const Text("Xác nhận thanh toán"),
        ),

        TextButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const PaymentHistoryScreen()),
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
  bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.money), label: 'Tra cứu nợ'),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Trang chủ'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Thanh toán'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blue,
        onTap: _onItemTapped,
      ),
);

    }

>>>>>>> 83330184000dffa4fa979d28eaa9e02413e06887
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
<<<<<<< HEAD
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


=======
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
>>>>>>> 83330184000dffa4fa979d28eaa9e02413e06887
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
<<<<<<< HEAD
              child: const Text("Thanh toán khoản nợ"),
=======
              child: const Text("Xác nhận thanh toán"),
>>>>>>> 83330184000dffa4fa979d28eaa9e02413e06887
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
<<<<<<< HEAD
=======
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.money), label: 'Tra cứu nợ'),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Trang chủ'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Thanh toán'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blue,
        onTap: _onItemTapped,
      ),
>>>>>>> 83330184000dffa4fa979d28eaa9e02413e06887
    );
  }
}
