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

  final List<Debt> data =
      await ChiTietChiTieuDBHelper().getDebtNotificationsByUserId(user.id!);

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
        backgroundColor: const Color.fromARGB(255, 112, 164, 206),
      ),
      body: _notifications.isEmpty
          ? const Center(child: Text('Không có thông báo nào'))
          : ListView.builder(
              itemCount: _notifications.length,
              itemBuilder: (context, index) {
                final item = _notifications[index];
                return ListTile(
                  leading: const Icon(Icons.notifications),
                  title: Text('Bạn nợ ${item.soTienPhaiTra.toStringAsFixed(0)} VNĐ'),
                  subtitle: Text(
                      '${item.moTaChiTieu} • Ngày: ${_formatDate(item.ngayChi)}'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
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
