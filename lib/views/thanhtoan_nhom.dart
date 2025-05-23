import 'package:app_ql_chi_tieu_nhom/views/lichsuthanhtoan_nhom.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

// Import các model
import '../models/nguoidung.dart';
import '../models/nhom.dart';
import '../models/chitietnhom.dart';
import '../models/chitieu.dart';
import '../models/chitietchitieu.dart';

// Import các database helper
import '../database/nhom_db_helper.dart';
import '../database/nguoidung_db_helper.dart';
import '../database/chitietnhom_db_helper.dart';
import '../database/chitieu_db_helper.dart';
import '../database/chitietchitieu_db_helper.dart';
import 'package:app_ql_chi_tieu_nhom/views/home.dart';
import 'package:app_ql_chi_tieu_nhom/views/thanhtoan_caNhan.dart';
import 'package:app_ql_chi_tieu_nhom/provider/UserProvider.dart';

// Import provider
import 'package:app_ql_chi_tieu_nhom/provider/UserProvider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  NguoiDung tester = NguoiDung(
    hoTen: "User Test",
    email: "test@example.com",
    matKhau: "123456",
    soTaiKhoan: "123456789",
    nganHang: "MB Bank",
    avatar: "",
  );

  int? kt = await NguoiDungDBHelper().layIdNguoiDungTheoTen(tester.hoTen);
  if (kt == null) {
    kt = await NguoiDungDBHelper().insertNguoiDung(tester);
  }

  UserProvider userProvider = UserProvider();
  NguoiDung? currentUser = await NguoiDungDBHelper().getNguoiDungById(kt);
  userProvider.setUser(currentUser!);

  runApp(
    ChangeNotifierProvider(
      create: (_) => userProvider,
      child: PaymentPageScreen(),
    ),
  );
}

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

  List<MemberPayment> _members = [];
  double totalAmount = 0;
  NguoiDung? _selectedPayer;

  NguoiDung? _currentUser;
  List<Groups> _userGroups = [];
  Groups? _selectedGroup;

  @override
  void initState() {
    super.initState();
    _initDB();
    _loadUserAndGroups();
  }

  Future<void> _initDB() async {
    int idNhom = await groupDB.insertGroup(Groups(name: 'Nhóm Du Lịch'));
    await userDB.insertNguoiDung(
      NguoiDung(
        hoTen: "Alice Nguyen",
        email: "alice@example.com",
        matKhau: "123456",
        soTaiKhoan: "1234567890",
        nganHang: "Vietcombank",
      ),
    );
    await userDB.insertNguoiDung(
      NguoiDung(
        hoTen: "Bob Tran",
        email: "bob@example.com",
        matKhau: "123456",
        soTaiKhoan: "9876543210",
        nganHang: "TPBank",
      ),
    );

    await detailDB.insertThanhVien(
      ChiTietNhom(
        uID: 1,
        nID: idNhom,
        vaiTro: 'Admin',
        ngayThamGia: DateTime.now(),
      ),
    );
    await detailDB.insertThanhVien(
      ChiTietNhom(
        uID: 2,
        nID: idNhom,
        vaiTro: 'Member',
        ngayThamGia: DateTime.now(),
      ),
    );

    await _loadMembers();
  }

  Future<void> _loadUserAndGroups() async {
    _currentUser =
        Provider.of<UserProvider>(context, listen: false).currentUser;
    if (_currentUser == null) return;
    _userGroups = await groupDB.getGroupsByUserID(_currentUser!.id!);
    if (_userGroups.isNotEmpty) {
      _selectedGroup = _userGroups.first;
      await _loadMembers();
    }

    setState(() {});
  }

  Future<void> _loadMembers() async {
    if (_selectedGroup == null || _selectedGroup!.id == null) return;
    List<NguoiDung> members = await userDB.getMembersByGroup(
      _selectedGroup!.id!,
    );
    setState(() {
      _members = members.map((m) => MemberPayment(user: m)).toList();
    });
  }

  void _calculatePayments() async {
    totalAmount =
        double.tryParse(totalAmountController.text.replaceAll('.', '')) ?? 0;
    if (totalAmount <= 0 || _selectedPayer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Vui lòng nhập số tiền hợp lệ và chọn người thanh toán",
          ),
        ),
      );
      return;
    }

    double totalWeight = _members.fold(0, (sum, m) => sum + m.factor);
    Map<MemberPayment, double> paymentShare = {
      for (var m in _members)
        m: totalWeight == 0 ? 0 : totalAmount * m.factor / totalWeight,
    };

    int chiTieuID = await chiTieuDB.insertChiTieu(
      ChiTieu(
        nhomID: _selectedGroup!.id!,
        soTien: totalAmount,
        moTa: 'Chi tiêu nhóm',
        ngayChi: DateTime.now().toIso8601String(),
        nguoiThanhToan: _selectedPayer!.id,
      ),
    );

    for (var entry in paymentShare.entries) {
      await chiTietChiTieuDB.insertChiTiet(
        ChiTietChiTieu(
          idChiTieu: chiTieuID,
          uId: entry.key.user.id!,
          heSoThanhToan: entry.key.factor,
          soTienPhaiTra: entry.value,
          trangThai: 'Chưa thanh toán',
        ),
      );
    }

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text("Chi Phí Thanh Toán"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children:
                  paymentShare.entries
                      .map(
                        (e) => ListTile(
                          title: Text(e.key.user.hoTen),
                          subtitle: Text(
                            "Phần chi trả: ${formatCurrency(e.value)}",
                          ),
                        ),
                      )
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
      if (RegExp(r'\d').hasMatch(value[i])) digitsBeforeCaret++;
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
      if (RegExp(r'\d').hasMatch(formatted[i])) digitCount++;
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
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text("Chỉnh sửa hệ số thanh toán"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    member.user.hoTen,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: Icon(Icons.remove_circle_outline),
                        onPressed: () {
                          if (currentFactor > 0)
                            setState(() => currentFactor -= 1);
                        },
                      ),
                      SizedBox(width: 20),
                      Text(
                        currentFactor.toStringAsFixed(1),
                        style: TextStyle(fontSize: 24),
                      ),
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
          },
        );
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
                
              ),
            ),
            SizedBox(height: 15),
            if (_userGroups.isEmpty)
              Text(
                "Người dùng không có nhóm!",
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
            if (_userGroups.isNotEmpty)
              Text(
                "Chọn nhóm",
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
            if (_userGroups.isNotEmpty)
              DropdownButton<Groups>(
                value: _selectedGroup,
                isExpanded: true,
                onChanged: (group) async {
                  setState(() {
                    _selectedGroup = group;
                  });
                  await _loadMembers();
                },
                items:
                    _userGroups
                        .map(
                          (g) =>
                              DropdownMenuItem(value: g, child: Text(g.name)),
                        )
                        .toList(),
              ),

            SizedBox(height: 15),

            if (_members.isNotEmpty)
              Text(
                "Chọn người thanh toán",
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
            if (_members.isNotEmpty)
              DropdownButton<NguoiDung>(
                value: _selectedPayer,
                hint: Text("Chọn người thanh toán"),
                isExpanded: true,
                onChanged: (user) {
                  setState(() => _selectedPayer = user);
                },
                items:
                    _members
                        .map(
                          (m) => DropdownMenuItem(
                            value: m.user,
                            child: Text(m.user.hoTen),
                          ),
                        )
                        .toList(),
              ),
            SizedBox(height: 20),
            if (_members.isNotEmpty)
              Expanded(
                child: ListView.builder(
                  itemCount: _members.where((m) => m.user.id != _selectedPayer?.id).length,
                  itemBuilder: (context, index) {
                    final filteredMembers =
                        _members
                            .where((m) => m.user.id != _selectedPayer?.id)
                            .toList();
                    final member = filteredMembers[index];
                    return ListTile(
                      title: Text(member.user.hoTen),
                      subtitle: Text(
                        "Hệ số: ${member.factor.toStringAsFixed(1)}",
                      ),
                      trailing: IconButton(
                        icon: Icon(Icons.edit),
                        onPressed: () async {
                          double? updatedFactor = await _editPaymentFactor(
                            member,
                          );
                          if (updatedFactor != null) {
                            setState(() => member.factor = updatedFactor);
                          }
                        },
                      ),
                    );
                  },
                ),
              ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _calculatePayments,
              child: Text("Tính toán và lưu chi tiêu"),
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
