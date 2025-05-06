import 'package:app_ql_chi_tieu_nhom/views/home.dart';
import 'package:flutter/material.dart';
import 'package:app_ql_chi_tieu_nhom/views/thanhtoan_caNhan.dart';
import 'package:app_ql_chi_tieu_nhom/provider/UserProvider.dart';
import 'package:app_ql_chi_tieu_nhom/provider/nhom_provider.dart';
import 'package:provider/provider.dart';
import 'package:app_ql_chi_tieu_nhom/models/giaodich.dart';

class PaymentHistoryScreen extends StatefulWidget {
  const PaymentHistoryScreen({super.key});

  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {

  int _selectedIndex = 0;
  List<GiaoDich> giaoDichList = [
  GiaoDich(id: 1, moTa: 'Thanh toán tiền ăn', soTien: 150000, ngay: DateTime(2024, 3, 30), trangThai: 'Thành công'),
  GiaoDich(id: 2, moTa: 'Chi phí nhóm đi chơi', soTien: 300000, ngay: DateTime(2024, 4, 2), trangThai: 'Thành công'),
];


  void _onItemTapped(int index) {
    final _currentUser = Provider.of<UserProvider>(context, listen: false).currentUser;
  if (index == 0) {
    setState(() {
      _selectedIndex = index;
    });
  } else if (index == 1) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const Home()),
    );
  } else if (index == 2) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => PaymentScreen(nguoiDung: _currentUser!),),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch sử thanh toán'),
        backgroundColor: Colors.blueAccent,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: 5, // Số lượng giao dịch mẫu
        itemBuilder: (context, index) {
          return Card(
            elevation: 3,
            margin: const EdgeInsets.symmetric(vertical: 10),
            child: ListTile(
              leading: Icon(Icons.payment, color: Colors.blueAccent),
              title: Text('Giao dịch #$index', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Ngày: 2024-03-30'),
                  Text('Số tiền: 200000 VND'),
                  Text('Trạng thái: Thành công', style: TextStyle(color: Colors.green)),
                ],
              ),
              trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            ),
          );
        },
      ),

      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          
          BottomNavigationBarItem(
            icon: Icon(Icons.money),
            label: 'Tra cứu nợ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Trang chủ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Thanh toán',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blue,
        onTap: _onItemTapped,
      ),
    );
  }
}
