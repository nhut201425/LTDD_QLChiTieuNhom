import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app_ql_chi_tieu_nhom/provider/UserProvider.dart';
import 'package:app_ql_chi_tieu_nhom/views/thanhtoan_caNhan.dart';
import 'package:app_ql_chi_tieu_nhom/views/lichsuthanhtoan_caNhan.dart';
import 'package:app_ql_chi_tieu_nhom/views/home.dart';
import 'package:app_ql_chi_tieu_nhom/views/edit_profile_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_ql_chi_tieu_nhom/views/dangnhap.dart';
import 'package:app_ql_chi_tieu_nhom/models/nguoidung.dart';

class ProfileScreen extends StatefulWidget {
  final NguoiDung? nguoiDung;
  const ProfileScreen({Key? key, this.nguoiDung}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _selectedIndex = 1;

  void _onItemTapped(int index) {
    final _currentUser = Provider.of<UserProvider>(context, listen: false).currentUser;
    if (index == 1) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const Home()),
      );
    } else if (index == 0) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const PaymentHistoryScreen()),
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
    final user = Provider.of<UserProvider>(context).currentUser;

    return Scaffold(
      appBar: AppBar(
  title: const Text('Thông tin cá nhân'),
  backgroundColor: const Color.fromARGB(255, 112, 164, 206),
  leading: IconButton(
    icon: const Icon(Icons.arrow_back),
    onPressed: () {
      Navigator.pop(context);
    },
  ),
  actions: [
    IconButton(
      icon: const Icon(Icons.logout),
      tooltip: 'Đăng xuất',
      onPressed: () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('userId'); // Xóa ID người dùng đã lưu

        if (!mounted) return;

        // Xoá user hiện tại khỏi Provider
        Provider.of<UserProvider>(context, listen: false).setUser(null);

        // Chuyển về màn hình đăng nhập
        // Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
        Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const Login()),
                );
      },
    ),
  ],
),

      body: SingleChildScrollView(
        child: Column(
          children: [
            // Thông tin cá nhân
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Thông tin cá nhân',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      ListTile(
                        leading: const Icon(Icons.person),
                        title: const Text('Họ tên'),
                        subtitle: Text(user?.hoTen ?? 'Chưa có thông tin'),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.email),
                        title: const Text('Email'),
                        subtitle: Text(user?.email ?? 'Chưa có email'),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Thông tin thanh toán
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Thông tin thanh toán',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      ListTile(
                        leading: const Icon(Icons.account_balance),
                        title: const Text('Ngân hàng'),
                        subtitle: Text(user?.nganHang ?? 'Chưa có ngân hàng'),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.credit_card),
                        title: const Text('Số tài khoản'),
                        subtitle: Text(user?.soTaiKhoan ?? 'Chưa có số tài khoản'),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Nút sửa thông tin
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const EditProfileScreen()),
                );
              },
              icon: const Icon(Icons.edit),
              label: const Text('Sửa thông tin'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                backgroundColor: Colors.blue,
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),

      

      // Thanh điều hướng dưới
      bottomNavigationBar: BottomNavigationBar(
        items: const [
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
