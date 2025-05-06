import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/nguoidung.dart';
import '../models/nhom.dart';
import '../models/chitietnhom.dart';
import '../database/nhom_db_helper.dart';
import '../database/nguoidung_db_helper.dart';
import '../database/chitietnhom_db_helper.dart';
import 'package:app_ql_chi_tieu_nhom/views/home.dart';
import 'package:app_ql_chi_tieu_nhom/views/lichsuthanhtoan_caNhan.dart';
import 'package:app_ql_chi_tieu_nhom/views/thanhtoan_caNhan.dart';
import 'package:app_ql_chi_tieu_nhom/provider/UserProvider.dart';

void main() {
  runApp(CreateGroupPageScreen());
}

class CreateGroupPageScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quản Lý Chi Tiêu Nhóm',
      debugShowCheckedModeBanner: false,
      home: CreateGroupPage(),
    );
  }
}

class CreateGroupPage extends StatefulWidget {
  @override
  _CreateGroupPageState createState() => _CreateGroupPageState();
}

class _CreateGroupPageState extends State<CreateGroupPage> {
  final TextEditingController _txtTenNhom = TextEditingController();
  //final FocusNode _focusTen = FocusNode(); // FocusNode để đặt con trỏ vào TextField
  List<NguoiDung> selectedUsers = [];
  int _newGroupid = 0;

  late Future<List<NguoiDung>> users;
  final NhomDBHelper nhom_dbHelper = NhomDBHelper();
  final NguoiDungDBHelper db = NguoiDungDBHelper();
  final ChiTietNhomDBHelper chiTietNhom_dbHelper = ChiTietNhomDBHelper();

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
  void initState() {
    super.initState();
    _initDBNguoiDung();
  }

  Future<void> _initDBNguoiDung() async {
    List<NguoiDung> nguoiDungs = await db.getNguoiDungs();

    if (nguoiDungs.isEmpty) {
      // Nếu danh sách trống, thêm một sinh viên mới
      NguoiDung user1 = NguoiDung(
        hoTen: "Alice Nguyen",
        email: "alice@example.com",
        matKhau: "123456",
        soTaiKhoan: "1234567890",
        nganHang: "Vietcombank",
        avatar: "https://i.pravatar.cc/150?img=1",
      );
      await db.insertNguoiDung(user1);
      NguoiDung user2 = NguoiDung(
        hoTen: "Bob Tran",
        email: "bob@example.com",
        matKhau: "123456",
        soTaiKhoan: "9876543210",
        nganHang: "TPBank",
        avatar: "https://i.pravatar.cc/150?img=2",
      );
      await db.insertNguoiDung(user2);
    }

    setState(() {
      users = db.getNguoiDungs();
    });
  }

  Future<void> _loadNguoiDung() async {
    List<NguoiDung> list = await db.getNguoiDungs();
    setState(() {
      users = list as Future<List<NguoiDung>>;
    });
  }

  Future<void> _themNhom() async {
    String name = _txtTenNhom.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: const Text("Vui lòng nhập đầy đủ thông tin")),
      );
      return;
    }

    Groups gr = Groups(name: name);
    _newGroupid = await nhom_dbHelper.insertGroup(gr);

    await _themThanhVienNhom();

    //Navigator.pop(context); // Quay lại màn hình trước
    //_txtTenNhom.clear();
    //FocusScope.of(context).requestFocus(_focusTen); // Đưa con trỏ về ô nhập tên nhóm
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Nhóm '$name'  đã được tạo với ${selectedUsers.length} bạn bè!",
        ),
      ),
    );
  }

  Future<void> _themThanhVienNhom() async {
    for (int i = 0; i < selectedUsers.length; i++) {
      await chiTietNhom_dbHelper.insertThanhVien(
        ChiTietNhom(
          nID: _newGroupid,
          uID: selectedUsers[i].id!,
          vaiTro: "member",
          ngayThamGia: DateTime.now(),
        ),
      );
    }
    // ScaffoldMessenger.of(context).showSnackBar(
    //   SnackBar(content: Text("Thêm các thành viên nhóm đã thành công!")),
    // );
  }

  @override
  void dispose() {
    _txtTenNhom.dispose();
    super.dispose();
  }

  void _showFriendsBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return FutureBuilder<List<NguoiDung>>(
          future: users, // <-- đọc từ database
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Lỗi: ${snapshot.error}'));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(child: Text('Không có người dùng nào.'));
            } else {
              List<NguoiDung> availableNguoiDung = snapshot.data!;

              return Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      "Chọn bạn bè",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF00BFA6),
                      ),
                    ),
                    SizedBox(height: 16),
                    Expanded(
                      child: ListView.builder(
                        itemCount: availableNguoiDung.length,
                        itemBuilder: (context, index) {
                          NguoiDung user = availableNguoiDung[index];
                          bool isSelected = selectedUsers.contains(user);
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundImage: NetworkImage(user.avatar ?? ""),
                            ),
                            title: Text(user.hoTen),
                            subtitle: Text(user.email),
                            trailing:
                                isSelected
                                    ? Icon(
                                      Icons.check,
                                      color: Color(0xFF00BFA6),
                                    )
                                    : null,
                            onTap: () {
                              setState(() {
                                if (isSelected) {
                                  selectedUsers.remove(user);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        "Đã hủy chọn ${user.hoTen}",
                                      ),
                                    ),
                                  );
                                } else {
                                  selectedUsers.add(user);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text("Đã thêm ${user.hoTen}"),
                                    ),
                                  );
                                }
                              });
                            },
                          );
                        },
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text("Xong"),
                    ),
                  ],
                ),
              );
            }
          },
        );
      },
    );
  }

  void _removeFriend(NguoiDung friend) {
    setState(() {
      selectedUsers.remove(friend);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Đã hủy chọn ${friend.hoTen}"),
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _resetForm() {
    _txtTenNhom.clear();
    setState(() {
      selectedUsers.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
          height: double.infinity,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage('image/background.png'),
              fit: BoxFit.cover,
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  //mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Tạo Nhóm Mới",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF00BFA6),
                      ),
                    ),
                    SizedBox(height: 24),
                    TextField(
                      controller: _txtTenNhom,
                      decoration: InputDecoration(
                        labelText: "Tên nhóm",
                        prefixIcon: Icon(Icons.group, color: Color(0xFF00BFA6)),
                      ),
                    ),

                    SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: ElevatedButton.icon(
                        onPressed: _showFriendsBottomSheet,
                        icon: Icon(Icons.person_add),
                        label: Text("Mời bạn bè"),
                      ),
                    ),
                    SizedBox(height: 16),
                    if (selectedUsers.isNotEmpty)
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children:
                            selectedUsers.map((friend) {
                              return Chip(
                                avatar: CircleAvatar(
                                radius: 30,
                                backgroundImage: NetworkImage(
                                  friend.avatar?.isNotEmpty == true
                                      ? friend.avatar!
                                      : 'https://i.pravatar.cc/150?img=3',
                                ),
                                onBackgroundImageError: (_, __) {
                                  // fallback nếu ảnh lỗi
                                },
                              ),
                                label: Text(friend.hoTen),
                                deleteIcon: Icon(Icons.close, size: 18),
                                onDeleted: () => _removeFriend(friend),
                                //backgroundColor: Color(0xFFE0F7F4),
                              );
                            }).toList(),
                      ),
                    SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          await _themNhom();
                          _resetForm();
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Text(
                            "Tạo nhóm",
                            style: TextStyle(fontSize: 20),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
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
        currentIndex: 0, // valid index
        selectedItemColor: Colors.grey, // visually disables highlight
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
      ),
    );
  }
}
