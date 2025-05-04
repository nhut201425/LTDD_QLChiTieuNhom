import 'package:flutter/material.dart';
import 'package:app_ql_chi_tieu_nhom/models/nguoidung.dart';
import 'package:app_ql_chi_tieu_nhom/views/home.dart';
import 'package:app_ql_chi_tieu_nhom/views/lichsuthanhtoan_caNhan.dart';
import 'package:app_ql_chi_tieu_nhom/database/db_helper.dart';

class PaymentScreen extends StatefulWidget {
  final NguoiDung nguoiDung;

  const PaymentScreen({super.key, required this.nguoiDung});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  int _selectedIndex = 2;
  int? _selectedPaymentMethod;
  double? _soTienNo;

  void _onItemTapped(int index) {
    if (index == 2) {
      setState(() {
        _selectedIndex = index;
      });
    } else if (index == 0) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const PaymentHistoryScreen()),
      );
    } else if (index == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const Home()),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _loadSoTienNo();
  }

  Future<void> _loadSoTienNo() async {
    final db = DatabaseHelper();
    double soTien = await db.getSoTienNoCaNhan(widget.nguoiDung.id!);
    setState(() {
      _soTienNo = soTien;
    });
  }

  Future<void> _thanhToan() async {
    final db = DatabaseHelper();
    await db.thanhToanChoNguoiDung(widget.nguoiDung.id!);
    await _loadSoTienNo(); // Cập nhật lại sau khi thanh toán
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Thanh toán thành công!")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thanh toán'),
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            const Text('Thông tin cá nhân', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: _boxDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Họ và tên: ${widget.nguoiDung.hoTen}', style: const TextStyle(fontSize: 16)),
                  Text('Email: ${widget.nguoiDung.email}', style: const TextStyle(fontSize: 16)),
                  Text('Số tài khoản: ${widget.nguoiDung.soTaiKhoan}', style: const TextStyle(fontSize: 16)),
                  Text('Ngân hàng: ${widget.nguoiDung.nganHang}', style: const TextStyle(fontSize: 16)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text('Phương thức thanh toán', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: _boxDecoration(),
              child: Column(
                children: [
                  _buildPaymentOption(1, 'Thẻ tín dụng / Ghi nợ', Icons.credit_card),
                  _buildPaymentOption(2, 'Ví điện tử', Icons.account_balance_wallet),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text('Tổng tiền cần thanh toán', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            _soTienNo == null
                ? const Center(child: CircularProgressIndicator())
                : Text('${_soTienNo!.toStringAsFixed(0)} VND', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Center(
              child: ElevatedButton(
                onPressed: _soTienNo != null && _soTienNo! > 0
                    ? () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text("Xác nhận Thanh toán"),
                            content: Text("Bạn có chắc chắn muốn thanh toán ${_soTienNo!.toStringAsFixed(0)} VND không?"),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(context), child: const Text("Hủy")),
                              TextButton(
                                onPressed: () async {
                                  Navigator.pop(context);
                                  await _thanhToan();
                                },
                                child: const Text("Đồng ý"),
                              ),
                            ],
                          ),
                        );
                      }
                    : null,
                child: const Text('Thanh toán ngay'),
              ),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PaymentHistoryScreen()),
                );
              },
              child: const Text(
                'Xem thêm lịch sử thanh toán',
                style: TextStyle(color: Colors.blue, decoration: TextDecoration.underline),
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

  BoxDecoration _boxDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      boxShadow: [
        BoxShadow(color: Colors.grey.withOpacity(0.3), spreadRadius: 2, blurRadius: 5, offset: const Offset(0, 3)),
      ],
    );
  }

  Widget _buildPaymentOption(int value, String title, IconData icon) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: Radio<int>(
        value: value,
        groupValue: _selectedPaymentMethod,
        onChanged: (val) {
          setState(() {
            _selectedPaymentMethod = val;
          });
        },
      ),
    );
  }
}
