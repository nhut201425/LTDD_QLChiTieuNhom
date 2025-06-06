import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app_ql_chi_tieu_nhom/provider/UserProvider.dart';
import 'package:app_ql_chi_tieu_nhom/views/lichsuthanhtoan_caNhan.dart';
import 'package:app_ql_chi_tieu_nhom/views/home.dart';
import 'package:app_ql_chi_tieu_nhom/database/nguoidung_db_helper.dart';
import 'package:app_ql_chi_tieu_nhom/views/thanhtoan_caNhan.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({Key? key}) : super(key: key);

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _bankNameController;
  late TextEditingController _bankAccountController;

  String? _selectedBank;
  final List<String> _banks = [
    'Vietcombank',
    'Techcombank',
    'BIDV',
    'Agribank',
    'ACB',
    'Sacombank',
    'MB Bank',
    'TPBank',
  ];

  @override
  void initState() {
    super.initState();
    final user = Provider.of<UserProvider>(context, listen: false).currentUser;
    _nameController = TextEditingController(text: user?.hoTen ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _bankNameController = TextEditingController(text: user?.nganHang ?? '');
    _bankAccountController = TextEditingController(text: user?.soTaiKhoan ?? '');
    _selectedBank = user?.nganHang;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _bankNameController.dispose();
    _bankAccountController.dispose();
    super.dispose();
  }

  void _saveProfile() async {
  final userProvider = Provider.of<UserProvider>(context, listen: false);
  final currentUser = userProvider.currentUser;

  if (currentUser != null) {
    final updatedUser = currentUser.copyWith(
      hoTen: _nameController.text,
      email: _emailController.text,
      nganHang: _selectedBank ?? '',
      soTaiKhoan: _bankAccountController.text,
    );

    // Cập nhật vào database
    await NguoiDungDBHelper().updateNguoiDung(updatedUser);

    // 🔄 Load lại từ database theo ID để chắc chắn lấy thông tin mới
    final refreshedUser = await NguoiDungDBHelper().getNguoiDungTheoID(currentUser.id!);

    if (refreshedUser != null) {
      // Cập nhật Provider
      userProvider.setUser(refreshedUser);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cập nhật thành công')),
      );

      Navigator.pop(context);
    }
  }
}



  void _onItemTapped(int index) {
    final _currentUser = Provider.of<UserProvider>(context, listen: false).currentUser;
  if (index == 0) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const PaymentHistoryScreen())
    );
    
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
        title: const Text('Sửa thông tin'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Họ tên'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _selectedBank,
              items: _banks
                  .map((bank) => DropdownMenuItem<String>(
                        value: bank,
                        child: Text(bank),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedBank = value;
                });
              },
              decoration: const InputDecoration(labelText: 'Ngân hàng'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _bankAccountController,
              decoration: const InputDecoration(labelText: 'Số tài khoản'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saveProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text(
                'Lưu thông tin',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
      
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.money), label: "Tra cứu nợ"),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Trang chủ"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Thông tin"),
        ],
        currentIndex: 0, // valid index
        selectedItemColor: Colors.grey, // visually disables highlight
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
      ),
    );
  }
}
