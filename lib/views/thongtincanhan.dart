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

// Giữ nguyên import...

class ProfileScreen extends StatefulWidget {
  final NguoiDung? nguoiDung;
  const ProfileScreen({Key? key, this.nguoiDung}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _selectedIndex = 1;

  void _onItemTapped(int index) {
    final _currentUser =
        Provider.of<UserProvider>(context, listen: false).currentUser;
    if (index == 1) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const Home()),
      );
    } else if (index == 0) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => PaymentHistoryScreen(nguoiDung: _currentUser!)),
      );
    } else if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PaymentScreen(nguoiDung: _currentUser!),
        ),
      );
    }
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận đăng xuất'),
        content: const Text('Bạn có chắc chắn muốn đăng xuất không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('userId');

              if (!mounted) return;
              Provider.of<UserProvider>(context, listen: false).setUser(null);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const Login()),
              );
            },
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = Provider.of<UserProvider>(context).currentUser;
    final user = widget.nguoiDung ?? currentUser;
    final isViewingFromGroup = widget.nguoiDung != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hồ sơ cá nhân'),
        backgroundColor: Colors.blue.shade600,
        actions: [
          if (!isViewingFromGroup)
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: _confirmLogout,
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 24),

            // Avatar và tên
            Center(
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 48,
                    backgroundImage: AssetImage('image/placeholder.jpg'),
                    backgroundColor: Colors.grey,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user?.hoTen ?? 'Chưa có tên',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.email ?? 'Chưa có email',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Thông tin cá nhân
            _buildSectionCard(
              icon: Icons.person_outline,
              title: 'Thông tin cá nhân',
              children: [
                _buildInfoTile(Icons.badge, 'Họ tên', user?.hoTen),
                _buildInfoTile(Icons.email_outlined, 'Email', user?.email),
              ],
            ),

            // Thông tin thanh toán
            _buildSectionCard(
              icon: Icons.credit_card,
              title: 'Thông tin thanh toán',
              children: [
                _buildInfoTile(Icons.account_balance, 'Ngân hàng', user?.nganHang),
                _buildInfoTile(Icons.confirmation_number, 'Số tài khoản', user?.soTaiKhoan),
              ],
            ),

            const SizedBox(height: 20),

            if (!isViewingFromGroup)
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const EditProfileScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.edit),
                label: const Text('Sửa thông tin'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

            const SizedBox(height: 30),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.money), label: 'Tra cứu nợ'),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Trang chủ'),
          BottomNavigationBarItem(icon: Icon(Icons.payment), label: 'Thanh toán'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blue,
        onTap: _onItemTapped,
      ),
    );
  }

  Widget _buildSectionCard({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
      child: Card(
        elevation: 3,
        shadowColor: Colors.grey.shade200,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: Colors.blue),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const Divider(height: 20),
              ...children,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String? value) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey.shade700),
      title: Text(label),
      subtitle: Text(value?.isNotEmpty == true ? value! : 'Chưa có thông tin'),
    );
  }
}
