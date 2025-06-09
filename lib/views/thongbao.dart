import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../provider/UserProvider.dart';
import '../models/debt.dart';
import '../database/chitietchitieu_db_helper.dart';
import '../views/home.dart';
import '../views/lichsuthanhtoan_caNhan.dart';
import '../views/thanhtoan_caNhan.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  List<Debt> _notifications = [];
  int _selectedIndex = 2;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  void _onItemTapped(int index) {
    final currentUser = Provider.of<UserProvider>(context, listen: false).currentUser;

    if (index == 1) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const Home()));
    } else if (index == 2 && currentUser != null) {
      Navigator.push(context, MaterialPageRoute(builder: (context) => PaymentScreen(nguoiDung: currentUser)));
    } else if (index == 0) {
      Navigator.push(context, MaterialPageRoute(builder: (context) => PaymentHistoryScreen()));
    }

    setState(() {
      _selectedIndex = index;
    });
  }

  void _loadNotifications() async {
    final user = Provider.of<UserProvider>(context, listen: false).currentUser;
    if (user == null || user.id == null) {
      setState(() {
        _notifications = [];
      });
      return;
    }

    final List<Debt> data = await ChiTietChiTieuDBHelper().getDebtNotificationsByUserId(user.id!);
    setState(() {
      _notifications = data.where((e) => e.trangThai != 'Đã thanh toán').toList();
    });
  }

  String _formatDate(String rawDate) {
    try {
      final parsed = DateFormat('yyyy-MM-dd').parse(rawDate);
      return DateFormat('dd/MM/yyyy').format(parsed);
    } catch (_) {
      return rawDate;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông báo'),
        backgroundColor: const Color.fromARGB(255, 100, 162, 230),
      ),
      body: _notifications.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_off, size: 80, color: Colors.grey),
                  const SizedBox(height: 10),
                  const Text('Không có thông báo nào', style: TextStyle(fontSize: 16, color: Colors.grey)),
                ],
              ),
            )
          : ListView.builder(
              itemCount: _notifications.length,
              padding: const EdgeInsets.all(12),
              itemBuilder: (context, index) {
                final item = _notifications[index];
                return Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color.fromARGB(255, 236, 220, 119),
                      child: Icon(Icons.warning_amber_rounded, color: Colors.white),
                    ),
                    title: Text(
                      'Bạn nợ ${NumberFormat("#,###").format(item.soTienPhaiTra)} VNĐ',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${item.moTaChiTieu}\nNgày: ${_formatDate(item.ngayChi)}',
                      style: const TextStyle(height: 1.4),
                    ),
                    isThreeLine: true,
                    trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                  ),
                );
              },
            ),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.money), label: 'Tra cứu nợ'),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Trang chủ'),
          BottomNavigationBarItem(icon: Icon(Icons.payment), label: 'Thanh toán'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
      ),
    );
  }
}
