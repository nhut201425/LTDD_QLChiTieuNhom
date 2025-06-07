import 'package:app_ql_chi_tieu_nhom/database/db_helper.dart';
import 'package:app_ql_chi_tieu_nhom/views/lichsuthanhtoan_caNhan.dart';
import 'package:app_ql_chi_tieu_nhom/views/thanhtoan_nhom.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:app_ql_chi_tieu_nhom/models/nhom.dart';
import 'package:app_ql_chi_tieu_nhom/models/chitietnhom.dart';
import 'package:app_ql_chi_tieu_nhom/models/nguoidung.dart';
import 'package:app_ql_chi_tieu_nhom/database/chitietnhom_db_helper.dart';
import 'package:app_ql_chi_tieu_nhom/database/nguoidung_db_helper.dart';
import 'package:app_ql_chi_tieu_nhom/views/lichsuthanhtoan_nhom.dart';
import 'package:app_ql_chi_tieu_nhom/views/thongtincanhan.dart';
import 'package:app_ql_chi_tieu_nhom/views/home.dart';
import 'package:app_ql_chi_tieu_nhom/views/thanhtoan_caNhan.dart';
import 'package:app_ql_chi_tieu_nhom/provider/UserProvider.dart';
import 'package:app_ql_chi_tieu_nhom/database/nhom_db_helper.dart';
import 'package:app_ql_chi_tieu_nhom/provider/nhom_provider.dart';
import 'package:intl/intl.dart';

class Member {
  final String name;
  final String role;
  double spending;

  Member({required this.name, required this.role, required this.spending});
}

class GroupInfoPage extends StatefulWidget {
  final Groups group;

  const GroupInfoPage({super.key, required this.group});

  @override
  State<GroupInfoPage> createState() => _GroupInfoPageState();
}

class _GroupInfoPageState extends State<GroupInfoPage> {
  List<Member> members = [];
  final ChiTietNhomDBHelper chiTietNhomDB = ChiTietNhomDBHelper();
  final NguoiDungDBHelper nguoiDungDB = NguoiDungDBHelper();
  bool isAdmin = false;
  final NhomDBHelper nhomDBHelper = NhomDBHelper();
  late Groups group;
  late Future<List<LSThanhToanNguoiDung>> _lichSuThanhToan;

  final List<Map<String, dynamic>> paymentHistory = [
    {'title': 'Thanh toán tiền ăn', 'time': '14/05/2025 13:41', 'status': true},
    {'title': 'Chia tiền du lịch', 'time': '14/05/2025 13:41', 'status': false},
  ];

  @override
  void initState() {
    super.initState();
    loadMembersAndRole();
    group = widget.group;
    _lichSuThanhToan = DatabaseHelper().getLSThanhToanNhomByID(
      widget.group.id!,
    );
  }

  // Hàm chọn ảnh và cập nhật vào database & giao diện (avatar hoặc ảnh nền nhóm)
  Future<void> _pickImage(bool isAvatar) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      String path = picked.path;

      // Cập nhật vào DB
      await nhomDBHelper.updateGroupImages(
        group.id!,
        isAvatar ? null : path,
        isAvatar ? path : null,
      );

      // Cập nhật local state
      setState(() {
        if (isAvatar) {
          group.avatarPath = path;
        } else {
          group.backgroundPath = path;
        }
      });
    }
  }

  // Hàm lấy danh sách thành viên và vai trò của họ trong nhóm
  Future<void> loadMembersAndRole() async {
    final currentUser =
        Provider.of<UserProvider>(context, listen: false).currentUser;
    if (currentUser == null || widget.group.id == null) return;

    final chiTietList = await chiTietNhomDB.getThanhVienByNhom(
      widget.group.id!,
    );
    List<Member> fetchedMembers = [];

    for (var ct in chiTietList) {
      final user = await nguoiDungDB.getNguoiDungById(ct.uID);
      if (user != null) {
        if (user.id == currentUser.id && ct.vaiTro == "admin") {
          isAdmin = true;
        }

        fetchedMembers.add(
          Member(
            name: user.hoTen,
            role: ct.vaiTro == "admin" ? "Quản trị" : "Thành viên",
            spending: 0,
          ),
        );
      }
    }

    setState(() {
      members = fetchedMembers;
    });
  }

  void _showOptions(Member member) {
    showModalBottomSheet(
      context: context,
      builder:
          (context) => Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.person),
                title: const Text('Thông tin cá nhân'),
                onTap: () async {
                  Navigator.pop(context);
                  // Lấy thông tin người dùng từ tên thành viên
                  final allUsers = await nguoiDungDB.getNguoiDungs();
                  final user = allUsers.firstWhere(
                    (u) => u.hoTen == member.name,
                    orElse:
                        () => NguoiDung(
                          id: -1,
                          hoTen: '',
                          email: '',
                          matKhau: '',
                          soTaiKhoan: '',
                          nganHang: '',
                        ),
                  );
                  if (user.id != -1) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProfileScreen(nguoiDung: user),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
    );
  }

  // Hàm hiển thị dialog thêm thành viên
  void _showAddMemberDialog() async {
    final allUsers = await nguoiDungDB.getNguoiDungs();
    final chiTietList = await chiTietNhomDB.getThanhVienByNhom(
      widget.group.id!,
    );
    final currentUserIds = chiTietList.map((ct) => ct.uID).toSet();

    final availableUsers =
        allUsers.where((user) => !currentUserIds.contains(user.id)).toList();

    NguoiDung? selectedUser;
    String selectedRole = 'Thành viên';

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Thêm thành viên'),
            content: StatefulBuilder(
              builder: (context, setState) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<NguoiDung>(
                      items:
                          availableUsers.map((user) {
                            return DropdownMenuItem<NguoiDung>(
                              value: user,
                              child: Text(user.hoTen),
                            );
                          }).toList(),
                      onChanged: (user) {
                        setState(() {
                          selectedUser = user;
                        });
                      },
                      decoration: const InputDecoration(
                        labelText: 'Chọn người dùng',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedRole,
                      items:
                          ['Thành viên', 'Quản trị'].map((role) {
                            return DropdownMenuItem(
                              value: role,
                              child: Text(role),
                            );
                          }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            selectedRole = value;
                          });
                        }
                      },
                      decoration: const InputDecoration(
                        labelText: 'Vai trò',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                );
              },
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Hủy'),
              ),
              TextButton(
                onPressed: () async {
                  if (selectedUser != null) {
                    final newMember = ChiTietNhom(
                      uID: selectedUser!.id!,
                      nID: widget.group.id!,
                      vaiTro: selectedRole == 'Quản trị' ? 'admin' : 'member',
                      ngayThamGia: DateTime.now(),
                    );

                    await chiTietNhomDB.insertThanhVien(newMember);
                    await loadMembersAndRole();

                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Thêm thành viên thành công'),
                      ),
                    );
                  }
                },
                child: const Text('Thêm'),
              ),
            ],
          ),
    );
  }

  // Hàm hiển thị dialog xác nhận xoá nhóm
  void _confirmDeleteGroup() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Xác nhận xoá nhóm'),
            content: const Text('Bạn có chắc chắn muốn xoá nhóm này không?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Huỷ'),
              ),
              TextButton(
                onPressed: () async {
                  // Gọi hàm xoá từ Provider thay vì DB trực tiếp
                  final currentUser =
                      Provider.of<UserProvider>(
                        context,
                        listen: false,
                      ).currentUser;
                  await Provider.of<GroupProvider>(
                    context,
                    listen: false,
                  ).deleteGroup(widget.group.id!, userId: currentUser!.id!);

                  if (context.mounted) Navigator.pop(context); // đóng dialog
                  if (context.mounted)
                    Navigator.pop(context); // quay lại trang Home

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Nhóm đã được xoá')),
                    );
                  }
                },
                child: const Text('Xoá nhóm'),
              ),
            ],
          ),
    );
  }

  void _showRemoveMemberDialog() async {
    final currentUser =
        Provider.of<UserProvider>(context, listen: false).currentUser;

    // Lọc danh sách thành viên khác admin hiện tại
    final removableMembers =
        members
            .where(
              (member) =>
                  !(member.name == currentUser?.hoTen &&
                      member.role == 'Quản trị'),
            )
            .toList();

    if (removableMembers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không có thành viên nào để xoá')),
      );
      return;
    }

    Member? selectedMember;

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Xoá thành viên'),
            content: StatefulBuilder(
              builder: (context, setState) {
                return DropdownButtonFormField<Member>(
                  value: selectedMember,
                  items:
                      removableMembers.map((member) {
                        return DropdownMenuItem<Member>(
                          value: member,
                          child: Text(member.name),
                        );
                      }).toList(),
                  onChanged: (member) {
                    setState(() {
                      selectedMember = member;
                    });
                  },
                  decoration: const InputDecoration(
                    labelText: 'Chọn thành viên',
                    border: OutlineInputBorder(),
                  ),
                );
              },
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Huỷ'),
              ),
              TextButton(
                onPressed: () async {
                  if (selectedMember != null) {
                    // Lấy user cần xoá từ DB theo tên
                    final allUsers = await nguoiDungDB.getNguoiDungs();
                    final userToRemove = allUsers.firstWhere(
                      (u) => u.hoTen == selectedMember!.name,
                      orElse:
                          () => NguoiDung(
                            id: -1,
                            hoTen: '',
                            email: '',
                            matKhau: '',
                            soTaiKhoan: '',
                            nganHang: '',
                          ),
                    );

                    if (userToRemove.id != -1) {
                      await chiTietNhomDB.deleteThanhVien(
                        userToRemove.id!,
                        widget.group.id!,
                      );
                      await loadMembersAndRole();

                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Đã xoá ${selectedMember!.name}'),
                        ),
                      );
                    }
                  }
                },
                child: const Text('Xoá'),
              ),
            ],
          ),
    );
  }

  // Xử lý chuyển tab dưới BottomNavigationBar
  void _onItemTapped(int index) {
    final _currentUser =
        Provider.of<UserProvider>(context, listen: false).currentUser;

    if (index == 0) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PaymentHistoryScreen()),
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông tin nhóm'),
        backgroundColor: Colors.teal,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (isAdmin)
            PopupMenuButton<String>(
              icon: const Icon(Icons.settings),
              onSelected: (value) {
                if (value == 'add') {
                  _showAddMemberDialog();
                } else if (value == 'remove_member') {
                  _showRemoveMemberDialog();
                } else if (value == 'delete_group') {
                  _confirmDeleteGroup();
                }
              },
              itemBuilder:
                  (context) => [
                    PopupMenuItem(
                      value: 'add',
                      child: Row(
                        children: const [
                          Icon(Icons.person_add, color: Colors.black54),
                          SizedBox(width: 8),
                          Text('Thêm thành viên'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'remove_member',
                      child: Row(
                        children: const [
                          Icon(Icons.person_remove, color: Colors.redAccent),
                          SizedBox(width: 8),
                          Text('Xoá thành viên'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete_group',
                      child: Row(
                        children: const [
                          Icon(Icons.delete, color: Colors.redAccent),
                          SizedBox(width: 8),
                          Text('Xoá nhóm'),
                        ],
                      ),
                    ),
                  ],
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.bottomCenter,
              children: [
                GestureDetector(
                  onTap: () => _pickImage(false),
                  child: Stack(
                    children: [
                      Container(
                        width: double.infinity,
                        height: 195,
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image:
                                group.backgroundPath != null
                                    ? FileImage(File(group.backgroundPath!))
                                    : const AssetImage('image/background.png')
                                        as ImageProvider,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const Positioned(
                        right: 15,
                        top: 15,
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: Colors.black54,
                          child: Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 0,
                  child: GestureDetector(
                    onTap: () => _pickImage(true),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircleAvatar(
                          radius: 45,
                          backgroundColor: Colors.white,
                          child: CircleAvatar(
                            radius: 40,
                            backgroundImage:
                                group.avatarPath != null
                                    ? FileImage(File(group.avatarPath!))
                                    : const AssetImage('image/background.png')
                                        as ImageProvider,
                          ),
                        ),
                        const Positioned(
                          right: 0,
                          bottom: 0,
                          child: CircleAvatar(
                            radius: 14,
                            backgroundColor: Colors.black54,
                            child: Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(
                      'Nhóm ${widget.group.name}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Thành viên',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: members.length,
                    itemBuilder: (context, index) {
                      final member = members[index];
                      final isAdminMember = member.role == 'Quản trị';
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                isAdminMember
                                    ? Colors.teal
                                    : Colors.grey.shade400,
                            child: Text(
                              member.name[0],
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Text(member.name),
                          subtitle: Text(member.role),
                          onTap: () => _showOptions(member),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Lịch sử thanh toán',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  FutureBuilder<List<LSThanhToanNguoiDung>>(
                    future: _lichSuThanhToan,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(child: CircularProgressIndicator());
                      } else if (snapshot.hasError) {
                        return Text('Lỗi: ${snapshot.error}');
                      } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return Text('Chưa có lịch sử thanh toán');
                      }

                      return ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: snapshot.data!.length,
                        itemBuilder: (context, index) {
                          final chitieu = snapshot.data![index];
                          final ngay = DateFormat(
                            'dd/MM/yyyy',
                          ).format(DateTime.parse(chitieu.ngayTaoChiTieu));
                          final tien = NumberFormat.currency(
                            locale: 'vi_VN',
                            symbol: '₫',
                          ).format(chitieu.soTien);
                          final trangThaiText =
                              chitieu.trangThai == 1
                                  ? 'Đã thanh toán'
                                  : 'Chưa thanh toán';
                          final trangThaiColor =
                              chitieu.trangThai == 1
                                  ? Colors.green
                                  : Colors.orange;

                          return Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
                            child: ListTile(
                              leading: Icon(
                                Icons.receipt_long,
                                color: Colors.blueAccent,
                              ),
                              title: Text('$ngay - $tien'),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Mô tả: ${chitieu.moTa}'),
                                  Text(
                                    'Trạng thái: $trangThaiText',
                                    style: TextStyle(color: trangThaiColor),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple.shade50,
                      foregroundColor: Colors.deepPurple,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) => PaymentHistoryPageScreen(
                                selectedGroup: widget.group,
                              ),
                          //builder: (_) => GroupPaymentsScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.history),
                    label: const Text('Lịch sử nhóm'),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => PaymentPage(selectedGroup: group),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Tạo thanh toán mới'),
                  ),
                ],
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
      ),
    );
  }
}
