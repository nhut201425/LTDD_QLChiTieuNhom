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
    _bankAccountController = TextEditingController(text: user?.soTaiKhoan ?? '');
    _selectedBank = user?.nganHang;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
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

      await NguoiDungDBHelper().updateNguoiDung(updatedUser);
      final refreshedUser = await NguoiDungDBHelper().getNguoiDungTheoID(currentUser.id!);

      if (refreshedUser != null) {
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
<<<<<<< HEAD
  if (index == 0) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => PaymentHistoryScreen(nguoiDung: _currentUser!))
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
=======
    if (index == 0) {
      Navigator.push(context, MaterialPageRoute(builder: (context) => const PaymentHistoryScreen()));
    } else if (index == 1) {
      Navigator.push(context, MaterialPageRoute(builder: (context) => const Home()));
    } else if (index == 2) {
      Navigator.push(context, MaterialPageRoute(builder: (context) => PaymentScreen(nguoiDung: _currentUser!)));
    }
>>>>>>> 83330184000dffa4fa979d28eaa9e02413e06887
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chỉnh sửa hồ sơ'),
        backgroundColor: Colors.indigo,
        elevation: 0,
      ),
      body: Container(
        color: Colors.indigo.shade50,
        padding: const EdgeInsets.all(16.0),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: ListView(
              children: [
                const Text(
                  "Thông tin cá nhân",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.indigo),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Họ tên',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _emailController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedBank,
                  decoration: const InputDecoration(
                    labelText: 'Ngân hàng',
                    prefixIcon: Icon(Icons.account_balance),
                    border: OutlineInputBorder(),
                  ),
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
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _bankAccountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Số tài khoản',
                    prefixIcon: Icon(Icons.credit_card),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 30),
                ElevatedButton.icon(
                  onPressed: _saveProfile,
                  icon: const Icon(Icons.save),
                  label: const Text('Lưu thông tin', style: TextStyle(fontSize: 16)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.money), label: "Tra cứu nợ"),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Trang chủ"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Thông tin"),
        ],
        currentIndex: 2,
        selectedItemColor: Colors.indigo,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
      ),
    );
  }
}
