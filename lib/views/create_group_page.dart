// Import các gói cần thiết
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Import các model
import '../models/nguoidung.dart';
import '../models/nhom.dart';
import '../models/chitietnhom.dart';

// Import các DB helper để thao tác cơ sở dữ liệu
import '../database/nhom_db_helper.dart';
import '../database/nguoidung_db_helper.dart';
import '../database/chitietnhom_db_helper.dart';

// Import các màn hình giao diện
import 'package:app_ql_chi_tieu_nhom/views/home.dart';
import 'package:app_ql_chi_tieu_nhom/views/lichsuthanhtoan_caNhan.dart';
import 'package:app_ql_chi_tieu_nhom/views/thanhtoan_caNhan.dart';
import 'package:app_ql_chi_tieu_nhom/provider/UserProvider.dart';

// Hàm main khởi tạo ứng dụng
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Tạo người dùng test nếu chưa tồn tại trong cơ sở dữ liệu
  NguoiDung tester = NguoiDung(
    hoTen: "User Test",
    email: "test@example.com",
    matKhau: "123456",
    soTaiKhoan: "123456789",
    nganHang: "MB Bank",
    avatar: "",
  );

  // Kiểm tra xem người dùng test đã tồn tại chưa
  int? kt = await NguoiDungDBHelper().layIdNguoiDungTheoTen(tester.hoTen);

  if (kt == null) {
    // Nếu chưa có thì thêm vào DB
    kt = await NguoiDungDBHelper().insertNguoiDung(tester);
  }

  // Khởi tạo provider người dùng
  UserProvider userProvider = UserProvider();

  // Lấy thông tin người dùng từ ID
  NguoiDung? currentUser = await NguoiDungDBHelper().getNguoiDungById(kt);
  userProvider.setUser(currentUser!);

  // Chạy app với provider
  runApp(
    ChangeNotifierProvider(
      create: (_) => userProvider,
      child: CreateGroupPageScreen(),
    ),
  );
}

// Widget màn hình gốc, bao bọc MaterialApp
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

// Widget chính của trang tạo nhóm
class CreateGroupPage extends StatefulWidget {
  @override
  _CreateGroupPageState createState() => _CreateGroupPageState();
}

class _CreateGroupPageState extends State<CreateGroupPage> {
  final TextEditingController _txtTenNhom =
      TextEditingController(); // Nhập tên nhóm
  List<NguoiDung> selectedUsers = []; // Danh sách người dùng được chọn
  int _newGroupid = 0; // ID nhóm mới được tạo
  TextEditingController _searchController =
      TextEditingController(); //Nhập tên người dùng cần tìm
  String _searchTerm = '';
  // DB helper cho các bảng
  late Future<List<NguoiDung>> users;
  final NhomDBHelper nhom_dbHelper = NhomDBHelper();
  final NguoiDungDBHelper db = NguoiDungDBHelper();
  final ChiTietNhomDBHelper chiTietNhom_dbHelper = ChiTietNhomDBHelper();

  // Xử lý chuyển tab dưới BottomNavigationBar
  void _onItemTapped(int index) {
    final _currentUser =
        Provider.of<UserProvider>(context, listen: false).currentUser;

    if (index == 0) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PaymentHistoryScreen(nguoiDung: _currentUser!)),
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
  void initState() {
    super.initState();
    _initDBNguoiDung(); // Load dữ liệu người dùng ban đầu
  }

  // Nếu chưa có người dùng nào, chèn dữ liệu mẫu
  Future<void> _initDBNguoiDung() async {
    List<NguoiDung> nguoiDungs = await db.getNguoiDungs();

    if (nguoiDungs.isEmpty) {
      await db.insertNguoiDung(
        NguoiDung(
          hoTen: "Alice Nguyen",
          email: "alice@example.com",
          matKhau: "123456",
          soTaiKhoan: "1234567890",
          nganHang: "Vietcombank",
          avatar: "https://i.pravatar.cc/150?img=1",
        ),
      );
      await db.insertNguoiDung(
        NguoiDung(
          hoTen: "Bob Tran",
          email: "bob@example.com",
          matKhau: "123456",
          soTaiKhoan: "9876543210",
          nganHang: "TPBank",
          avatar: "https://i.pravatar.cc/150?img=2",
        ),
      );
    }

    setState(() {
      users = db.getNguoiDungs();
    });
  }

  // Tạo nhóm mới
  Future<void> _themNhom() async {
    String name = _txtTenNhom.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Vui lòng nhập đầy đủ thông tin")));
      return;
    }

    // 1. Tạo nhóm
    Groups gr = Groups(name: name);
    _newGroupid = await nhom_dbHelper.insertGroup(gr);

    // 2. Thêm người tạo nhóm là admin
    final currentUser =
        Provider.of<UserProvider>(context, listen: false).currentUser;
    if (currentUser != null && currentUser.id != null) {
      await chiTietNhom_dbHelper.insertThanhVien(
        ChiTietNhom(
          nID: _newGroupid,
          uID: currentUser.id!,
          vaiTro: "admin",
          ngayThamGia: DateTime.now(),
        ),
      );
    }

    // 3. Thêm các thành viên được chọn
    for (NguoiDung user in selectedUsers) {
      await chiTietNhom_dbHelper.insertThanhVien(
        ChiTietNhom(
          nID: _newGroupid,
          uID: user.id!,
          vaiTro: "member",
          ngayThamGia: DateTime.now(),
        ),
      );
    }

    // 4. Thông báo tạo thành công
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Nhóm '$name' đã được tạo với ${selectedUsers.length + 1} thành viên!",
        ),
      ),
    );

    _resetForm(); // Reset lại form sau khi tạo
  }

  @override
  void dispose() {
    _txtTenNhom.dispose();
    _searchController.dispose(); // dispose thêm controller mới
    super.dispose();
  }

  // Hiển thị bottom sheet để chọn bạn bè
  void _showFriendsBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return FutureBuilder<List<NguoiDung>>(
              future: users,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Lỗi: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(child: Text('Không có người dùng nào.'));
                } else {
                  final _currentUser =
                      Provider.of<UserProvider>(
                        context,
                        listen: false,
                      ).currentUser;
                  List<NguoiDung> allUsers = snapshot.data!;
                  List<NguoiDung> filteredUsers =
                      allUsers
                          .where(
                            (user) =>
                                (user.id !=
                                    _currentUser!.id) && // loại bỏ current user
                                (user.hoTen.toLowerCase().contains(
                                      _searchTerm.toLowerCase(),
                                    ) ||
                                    user.email.toLowerCase().contains(
                                      _searchTerm.toLowerCase(),
                                    )),
                          )
                          .toList();

                  return Container(
                    padding: const EdgeInsets.all(16),
                    height: MediaQuery.of(context).size.height * 0.8,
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
                        // 🔍 Thanh tìm kiếm
                        TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Tìm theo tên hoặc email',
                            prefixIcon: Icon(Icons.search),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onChanged: (value) {
                            setState(() {
                              _searchTerm = value;
                            });
                          },
                        ),
                        SizedBox(height: 16),
                        Expanded(
                          child: ListView.builder(
                            itemCount: filteredUsers.length,
                            itemBuilder: (context, index) {
                              NguoiDung user = filteredUsers[index];
                              bool isSelected = selectedUsers.contains(user);
                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundImage: NetworkImage(
                                    user.avatar ?? "",
                                  ),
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
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            "Đã hủy chọn ${user.hoTen}",
                                          ),
                                        ),
                                      );
                                    } else {
                                      selectedUsers.add(user);
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            "Đã thêm ${user.hoTen}",
                                          ),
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
      },
    );
  }

  // Xóa người bạn đã chọn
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

  // Reset form
  void _resetForm() {
    _txtTenNhom.clear();
    setState(() {
      selectedUsers.clear();
    });
  }

  // Giao diện chính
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
            padding: const EdgeInsets.all(24),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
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
                    // Hiển thị danh sách bạn bè được chọn
                    if (selectedUsers.isNotEmpty)
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children:
                            selectedUsers.map((friend) {
                              return Chip(
                                avatar: CircleAvatar(
                                  backgroundImage: NetworkImage(
                                    friend.avatar?.isNotEmpty == true
                                        ? friend.avatar!
                                        : 'https://i.pravatar.cc/150?img=3',
                                  ),
                                ),
                                label: Text(friend.hoTen),
                                deleteIcon: Icon(Icons.close, size: 18),
                                onDeleted: () => _removeFriend(friend),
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
        currentIndex: 0,
        selectedItemColor: Colors.grey,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
      ),
    );
  }
}
