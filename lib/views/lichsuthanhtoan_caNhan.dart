import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app_ql_chi_tieu_nhom/views/home.dart';
import 'package:app_ql_chi_tieu_nhom/views/thanhtoan_caNhan.dart';
import 'package:app_ql_chi_tieu_nhom/provider/UserProvider.dart';
import 'package:app_ql_chi_tieu_nhom/models/debt.dart';
import 'package:app_ql_chi_tieu_nhom/database/chitietchitieu_db_helper.dart';
import 'package:intl/intl.dart';

class PaymentHistoryScreen extends StatefulWidget {
  const PaymentHistoryScreen({super.key});

  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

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
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
    );
  }
}
