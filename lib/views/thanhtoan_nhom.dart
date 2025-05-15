import 'package:app_ql_chi_tieu_nhom/views/lichsuthanhtoan_nhom.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/nguoidung.dart';
import '../models/nhom.dart';
import '../models/chitietnhom.dart';
import '../models/chitieu.dart';
import '../models/chitietchitieu.dart';
import '../database/nhom_db_helper.dart';
import '../database/nguoidung_db_helper.dart';
import '../database/chitietnhom_db_helper.dart';
import '../database/chitieu_db_helper.dart';
import '../database/chitietchitieu_db_helper.dart';
import 'package:app_ql_chi_tieu_nhom/views/home.dart';
import 'package:app_ql_chi_tieu_nhom/views/thanhtoan_caNhan.dart';
import 'package:app_ql_chi_tieu_nhom/provider/UserProvider.dart';

// void main() {
//   runApp(PaymentPageScreen());
// }

class MemberPayment {
  final NguoiDung user;
  double factor;

  MemberPayment({required this.user, this.factor = 1});
}

class PaymentPageScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quản Lý Chi Tiêu Nhóm',
      debugShowCheckedModeBanner: false,
      home: PaymentPage(),
    );
  }
}

class PaymentPage extends StatefulWidget {
  @override
  _PaymentPageState createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final NguoiDungDBHelper userDB = NguoiDungDBHelper();
  final NhomDBHelper groupDB = NhomDBHelper();
  final ChiTietNhomDBHelper detailDB = ChiTietNhomDBHelper();
  final ChiTieuDBHelper chiTieuDB = ChiTieuDBHelper();
  final ChiTietChiTieuDBHelper chiTietChiTieuDB = ChiTietChiTieuDBHelper();
  final TextEditingController totalAmountController = TextEditingController();

  final NumberFormat currencyFormat = NumberFormat.currency(
    locale: 'vi_VN',
    symbol: '',
    decimalDigits: 0,
  );

  int idNhom = 0;
  List<MemberPayment> _members = [];
  double totalAmount = 0;
  NguoiDung? _selectedPayer;

  @override
  void initState() {
    super.initState();
    _initDB();
  }

  Future<void> _initDB() async {
    idNhom = await groupDB.insertGroup(Groups(name: 'Nhóm Du Lịch'));

    await userDB.insertNguoiDung(NguoiDung(
      hoTen: "Alice Nguyen",
      email: "alice@example.com",
      matKhau: "123456",
      soTaiKhoan: "1234567890",
      nganHang: "Vietcombank",
    ));

    await userDB.insertNguoiDung(NguoiDung(
      hoTen: "Bob Tran",
      email: "bob@example.com",
      matKhau: "123456",
      soTaiKhoan: "9876543210",
      nganHang: "TPBank",
    ));

    await detailDB.insertThanhVien(ChiTietNhom(
      uID: 1,
      nID: idNhom,
      vaiTro: 'Admin',
      ngayThamGia: DateTime.now(),
    ));
    await detailDB.insertThanhVien(ChiTietNhom(
      uID: 2,
      nID: idNhom,
      vaiTro: 'Member',
      ngayThamGia: DateTime.now(),
    ));

    await _loadMembers();
  }

  Future<void> _loadMembers() async {
    List<NguoiDung> members = await userDB.getMembersByGroup(idNhom);
    setState(() {
      _members = members.map((m) => MemberPayment(user: m)).toList();
      _selectedPayer = _members.isNotEmpty ? _members.first.user : null;
    });
  }

  void _calculatePayments() async {
    totalAmount =
        double.tryParse(totalAmountController.text.replaceAll('.', '')) ?? 0;
    if (totalAmount <= 0 || _selectedPayer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Vui lòng nhập số tiền hợp lệ và chọn người thanh toán")),
      );
      return;
    }

    double totalWeight = _members.fold(0, (sum, m) => sum + m.factor);
    Map<MemberPayment, double> paymentShare = {
      for (var m in _members)
        m: (totalWeight == 0 ? 0 : totalAmount * m.factor / totalWeight)
    };

    int chiTieuID = await chiTieuDB.insertChiTieu(ChiTieu(
      nhomID: idNhom,
      soTien: totalAmount,
      moTa: 'Chi tiêu nhóm',
      ngayChi: DateTime.now().toIso8601String(),
      nguoiThanhToan: _selectedPayer!.id,
    ));

    for (var entry in paymentShare.entries) {
      await chiTietChiTieuDB.insertChiTiet(ChiTietChiTieu(
        idChiTieu: chiTieuID,
        uId: entry.key.user.id!,
        heSoThanhToan: entry.key.factor,
        soTienPhaiTra: entry.value,
        trangThai: 'Chưa thanh toán',
      ));
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Chi Phí Thanh Toán"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: paymentShare.entries
              .map((e) => ListTile(
                    title: Text(e.key.user.hoTen),
                    subtitle:
                        Text("Phần chi trả: ${formatCurrency(e.value)}"),
                  ))
              .toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Đóng"),
          ),
        ],
      ),
    );
  }

  String formatCurrency(double value) {
    return "${currencyFormat.format(value)} VNĐ";
  }

  void _formatTotalAmount(String value) {
    int caretPosition = totalAmountController.selection.start;
    int digitsBeforeCaret = 0;
    for (int i = 0; i < caretPosition; i++) {
      if (RegExp(r'\d').hasMatch(value[i])) {
        digitsBeforeCaret++;
      }
    }

    String digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      totalAmountController.value = TextEditingValue(text: '');
      return;
    }

    double number = double.parse(digits);
    String formatted = currencyFormat.format(number);

    int newCaretPosition = 0;
    int digitCount = 0;
    for (int i = 0; i < formatted.length; i++) {
      if (RegExp(r'\d').hasMatch(formatted[i])) {
        digitCount++;
      }
      if (digitCount >= digitsBeforeCaret) {
        newCaretPosition = i + 1;
        break;
      }
    }

    totalAmountController.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: newCaretPosition),
    );
  }

  Future<double?> _editPaymentFactor(MemberPayment member) async {
    double currentFactor = member.factor;

    return showDialog<double>(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setState) {
          return AlertDialog(
            title: Text("Chỉnh sửa hệ số thanh toán"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(member.user.hoTen,
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: Icon(Icons.remove_circle_outline),
                      onPressed: () {
                        if (currentFactor > 0) {
                          setState(() => currentFactor -= 1);
                        }
                      },
                    ),
                    SizedBox(width: 20),
                    Text(currentFactor.toStringAsFixed(1),
                        style: TextStyle(fontSize: 24)),
                    SizedBox(width: 20),
                    IconButton(
                      icon: Icon(Icons.add_circle_outline),
                      onPressed: () {
                        setState(() => currentFactor += 1);
                      },
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("Hủy"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, currentFactor),
                child: Text("Lưu"),
              ),
            ],
          );
        });
      },
    );
  }

  // Xử lý chuyển tab dưới BottomNavigationBar
  void _onItemTapped(int index) {
    final _currentUser =
        Provider.of<UserProvider>(context, listen: false).currentUser;

    if (index == 0) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PaymentHistoryPageScreen()),
      );
    } else if (index == 1) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const Home()));
    } else if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentScreen(nguoiDung: _currentUser!),
        ),
      );
    }
  }

  @override
  void dispose() {
    totalAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Thanh Toán")),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('image/background.png'),
            fit: BoxFit.cover,
          ),
        ),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: totalAmountController,
              keyboardType: TextInputType.number,
              onChanged: _formatTotalAmount,
              decoration: InputDecoration(
                labelText: "Tổng số tiền",
                prefixIcon: Icon(Icons.attach_money),
              ),
            ),
            // DropdownButton<NguoiDung>(
            //   hint: Text("Chọn người thanh toán"),
            //   value: _selectedPayer,
            //   isExpanded: true,
            //   onChanged: (NguoiDung? value) {
            //     setState(() {
            //       _selectedPayer = value;
            //     });
            //   },
            //   items: _members
            //       .map((m) => DropdownMenuItem(
            //             value: m.user,
            //             child: Text(m.user.hoTen),
            //           ))
            //       .toList(),
            // ),
            SizedBox(height: 15),
            ElevatedButton(
              onPressed: _calculatePayments,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
              child: Text("Tính toán chi phí"),
            ),
            SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: _members.length,
                itemBuilder: (context, index) {
                  final member = _members[index];
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Icon(Icons.person),
                      ),
                      title: Text(member.user.hoTen),
                      subtitle: Text(
                          "Hệ số thanh toán: ${member.factor.toStringAsFixed(1)}"),
                      trailing: IconButton(
                        icon: Icon(Icons.edit),
                        onPressed: () async {
                          double? newFactor =
                              await _editPaymentFactor(member);
                          if (newFactor != null) {
                            setState(() {
                              member.factor = newFactor;
                            });
                          }
                        },
                      ),
                    ),
                  );
                },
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
        currentIndex: 0,
        selectedItemColor: Colors.grey,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
      )
    );
  }
}
