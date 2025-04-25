import 'package:flutter/material.dart';
import '../models/nguoidung.dart';
import '../models/nhom.dart';

void main() {
  runApp(CreateGroupPageScreen());
}

class CreateGroupPageScreen extends StatelessWidget {
  final ThemeData brightTheme = ThemeData(
    primaryColor: Color(0xFF00BFA6),
    scaffoldBackgroundColor: Color(0xFFF8F9FA),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.white,
      elevation: 2,
      titleTextStyle: TextStyle(
        color: Colors.black87,
        fontSize: 24,
        fontWeight: FontWeight.bold,
      ),
      iconTheme: IconThemeData(color: Colors.black87),
      centerTitle: true,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Color.fromARGB(255, 2, 77, 252),
        foregroundColor: Colors.white,
        textStyle: TextStyle(fontWeight: FontWeight.bold),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Color(0xFF00BFA6)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Color(0xFF00BFA6), width: 2),
      ),
      labelStyle: TextStyle(color: Colors.black87),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quản Lý Chi Tiêu Nhóm',
      debugShowCheckedModeBanner: false,
      theme: brightTheme,
      home: CreateGroupPage(),
    );
  }
}

class CreateGroupPage extends StatefulWidget {
  @override
  _CreateGroupPageState createState() => _CreateGroupPageState();
}

class _CreateGroupPageState extends State<CreateGroupPage> {
  final TextEditingController groupNameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  List<NguoiDung> selectedUsers = [];
  List<Groups> createdGroups = [];

  final List<NguoiDung> availableNguoiDung = [
    NguoiDung(
      id: 1,
      hoTen: "Alice Nguyen",
      email: "alice@example.com",
      matKhau: "123456",
      soTaiKhoan: "1234567890",
      nganHang: "Vietcombank",
      avatar: "https://i.pravatar.cc/150?img=1",
    ),
    NguoiDung(
      id: 2,
      hoTen: "Bob Tran",
      email: "bob@example.com",
      matKhau: "123456",
      soTaiKhoan: "9876543210",
      nganHang: "TPBank",
      avatar: "https://i.pravatar.cc/150?img=2",
    ),
    NguoiDung(
      id: 3,
      hoTen: "Charlie Le",
      email: "charlie@example.com",
      matKhau: "123456",
      soTaiKhoan: "555666777",
      nganHang: "ACB",
      avatar: "https://i.pravatar.cc/150?img=3",
    ),
  ];

  @override
  void dispose() {
    groupNameController.dispose();
    descriptionController.dispose();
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
        return Container(
          height: 400,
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
                              ? Icon(Icons.check, color: Color(0xFF00BFA6))
                              : null,
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            selectedUsers.remove(user);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("Đã hủy chọn ${user.hoTen}"),
                              ),
                            );
                          } else {
                            selectedUsers.add(user);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Đã thêm ${user.hoTen}")),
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
    groupNameController.clear();
    descriptionController.clear();
    setState(() {
      selectedUsers.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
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
                  mainAxisSize: MainAxisSize.min,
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
                      controller: groupNameController,
                      decoration: InputDecoration(
                        labelText: "Tên nhóm",
                        prefixIcon: Icon(Icons.group, color: Color(0xFF00BFA6)),
                      ),
                    ),
                    SizedBox(height: 16),
                    TextField(
                      controller: descriptionController,
                      decoration: InputDecoration(
                        labelText: "Mô tả (tuỳ chọn)",
                        prefixIcon: Icon(
                          Icons.description,
                          color: Color(0xFF00BFA6),
                        ),
                      ),
                      maxLines: 2,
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
                                  backgroundImage: NetworkImage(friend.avatar!),
                                ),
                                label: Text(friend.hoTen),
                                deleteIcon: Icon(Icons.close, size: 18),
                                onDeleted: () => _removeFriend(friend),
                                backgroundColor: Color(0xFFE0F7F4),
                              );
                            }).toList(),
                      ),
                    SizedBox(height: 16),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Color(0xFFE0F7F4),
                          child: Icon(Icons.photo, color: Color(0xFF00BFA6)),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              // TODO: Tích hợp chức năng chọn ảnh từ gallery
                            },
                            icon: Icon(Icons.camera_alt),
                            label: Text("Chọn ảnh đại diện"),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          String name = groupNameController.text.trim();
                          if (name.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Vui lòng nhập tên nhóm")),
                            );
                            return;
                          }

                          Groups newGroup = Groups(id: 1, name: name);

                          setState(() {
                            createdGroups.add(newGroup);
                          });

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                "Nhóm '$name' đã được tạo với ${selectedUsers.length} bạn bè!",
                              ),
                            ),
                          );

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
    );
  }
}
