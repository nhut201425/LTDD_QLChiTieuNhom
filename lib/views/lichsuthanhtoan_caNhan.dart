import 'package:flutter/material.dart';
<<<<<<< HEAD
import 'package:intl/intl.dart';

import '../models/nguoidung.dart';
import '../models/chitietchitieu.dart';
import '../models/chitieu.dart';
import '../database/chitietchitieu_db_helper.dart';
import '../database/chitieu_db_helper.dart';
import '../database/nhom_db_helper.dart';
=======
import 'package:provider/provider.dart';
import 'package:app_ql_chi_tieu_nhom/views/home.dart';
import 'package:app_ql_chi_tieu_nhom/views/thanhtoan_caNhan.dart';
import 'package:app_ql_chi_tieu_nhom/provider/UserProvider.dart';
import 'package:app_ql_chi_tieu_nhom/models/debt.dart';
import 'package:app_ql_chi_tieu_nhom/database/chitietchitieu_db_helper.dart';

>>>>>>> 83330184000dffa4fa979d28eaa9e02413e06887

class PaymentHistoryScreen extends StatefulWidget {
  final NguoiDung nguoiDung;

  const PaymentHistoryScreen({super.key, required this.nguoiDung});

  @override
  State<PaymentHistoryScreen> createState() => _LichSuThanhToanCaNhanScreenState();
}

<<<<<<< HEAD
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
=======
class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  int _selectedIndex = 0;
  late Future<List<Debt>> _debtsFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user = Provider.of<UserProvider>(context, listen: false).currentUser;
    if (user != null) {
      _debtsFuture = ChiTietChiTieuDBHelper().getKhoanNoCuaNguoiDung(user.id!);
    }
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

    setState(() {
      _selectedIndex = index;
>>>>>>> 83330184000dffa4fa979d28eaa9e02413e06887
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
<<<<<<< HEAD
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
=======
      appBar: AppBar(
        title: const Text('Lịch sử khoản nợ'),
        backgroundColor: Colors.blueAccent,
      ),
      body: FutureBuilder<List<Debt>>(
        future: _debtsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Bạn không có khoản nợ nào.'));
          }

          final debts = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: debts.length,
            itemBuilder: (context, index) {
              final debt = debts[index];
              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 10),
                child: ListTile(
                  leading: const Icon(Icons.attach_money, color: Colors.blueAccent),
                  title: Text(debt.moTaChiTieu, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Ngày chi: ${debt.ngayChi}'),
                      Text('Số tiền phải trả: ${debt.soTienPhaiTra.toStringAsFixed(0)} VND'),
                      Text(
                        'Trạng thái: ${debt.trangThai}',
                        style: TextStyle(
                          color: debt.trangThai.toLowerCase() == 'đã trả' ? Colors.green : Colors.orange,
                        ),
                      ),
                    ],
                  ),
                  trailing: debt.trangThai.toLowerCase().contains('chưa')
    ? ElevatedButton(
        onPressed: () {
          final currentUser = Provider.of<UserProvider>(context, listen: false).currentUser;
          if (currentUser != null) {
             Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PaymentScreen(nguoiDung: currentUser,selectedDebt: debt, ),
          ),
        );
          }
        },
        child: const Text('Thanh toán'),
      )
    : const Icon(Icons.check_circle, color: Colors.green),

                ),
              );
            },
          );
        },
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
>>>>>>> 83330184000dffa4fa979d28eaa9e02413e06887
    );
  }
}
