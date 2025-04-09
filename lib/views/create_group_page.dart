import 'package:flutter/material.dart';
import '../models/friend.dart';
import '../models/group.dart';

/// MyApp sử dụng theme lấy cảm hứng từ Eva Unit-01
class CreateGroupPageScreen extends StatelessWidget {
  
  // Tạo theme với tông màu chủ đạo mạnh mẽ
  final ThemeData evaTheme = ThemeData(
    primaryColor: Color(0xFF6A0DAD), // Sắc tím đậm
    scaffoldBackgroundColor: Colors.black,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 24,
        fontWeight: FontWeight.bold,
      ),
      centerTitle: true,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Color(0xFF6A0DAD),
        foregroundColor: Colors.white,
        textStyle: TextStyle(fontWeight: FontWeight.bold),
        shadowColor: Colors.redAccent,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white.withOpacity(0.8),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Color(0xFF6A0DAD)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Color(0xFF6A0DAD), width: 2),
      ),
      labelStyle: TextStyle(color: Color(0xFF6A0DAD)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quản Lý Chi Tiêu Nhóm - Eva Theme',
      debugShowCheckedModeBanner: false,
      theme: evaTheme,
      home: CreateGroupPage(),
    );
  }
}

/// Một mô hình bạn bè đơn giản

/// Trang tạo nhóm với chức năng chọn bạn bè từ danh sách mẫu
class CreateGroupPage extends StatefulWidget {
  @override
  _CreateGroupPageState createState() => _CreateGroupPageState();
}

class _CreateGroupPageState extends State<CreateGroupPage> {
  final TextEditingController groupNameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  // Danh sách bạn bè đã chọn
  List<Friend> selectedFriends = [];
  List<Group> createdGroups = [];

  // Danh sách bạn bè mẫu (có thể lấy từ API hoặc database trong thực tế)
  final List<Friend> availableFriends = [
    Friend(
      name: "Alice Nguyen",
      email: "alice@example.com",
      avatarUrl: "https://i.pravatar.cc/150?img=1",
    ),
    Friend(
      name: "Bob Tran",
      email: "bob@example.com",
      avatarUrl: "https://i.pravatar.cc/150?img=2",
    ),
    Friend(
      name: "Charlie Le",
      email: "charlie@example.com",
      avatarUrl: "https://i.pravatar.cc/150?img=3",
    ),
    Friend(
      name: "David Pham",
      email: "david@example.com",
      avatarUrl: "https://i.pravatar.cc/150?img=4",
    ),
    Friend(
      name: "Eva Hoang",
      email: "eva@example.com",
      avatarUrl: "https://i.pravatar.cc/150?img=5",
    ),
  ];

  @override
  void dispose() {
    groupNameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  /// Mở bottom sheet để chọn bạn bè từ danh sách có sẵn
  void _showFriendsBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white.withOpacity(0.95),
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
                  color: Color(0xFF6A0DAD),
                ),
              ),
              SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: availableFriends.length,
                  itemBuilder: (context, index) {
                    Friend friend = availableFriends[index];
                    bool isSelected = selectedFriends.contains(friend);
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundImage: NetworkImage(friend.avatarUrl),
                      ),
                      title: Text(friend.name),
                      subtitle: Text(friend.email),
                      trailing:
                          isSelected
                              ? Icon(Icons.check, color: Color(0xFF6A0DAD))
                              : null,
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            selectedFriends.remove(friend);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("Đã hủy chọn ${friend.name}"),
                                duration: Duration(seconds: 1),
                              ),
                            );
                          } else {
                            selectedFriends.add(friend);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("Đã thêm ${friend.name}"),
                                duration: Duration(seconds: 1),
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
      },
    );
  }

  /// Xoá bạn khỏi danh sách đã chọn
  void _removeFriend(Friend friend) {
    setState(() {
      selectedFriends.remove(friend);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Đã hủy chọn ${friend.name}"),
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _resetForm() {
    groupNameController.clear();
    descriptionController.clear();
    setState(() {
      selectedFriends.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Cho phép mở rộng nội dung sau AppBar để tạo hiệu ứng đè lên nền
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text("Tạo Nhóm Mới"),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.black, Color(0xFF6A0DAD)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.black, Color(0xFF6A0DAD).withOpacity(0.8)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 100, 24, 24),
            child: Card(
              color: Colors.white.withOpacity(0.9),
              elevation: 12,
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
                        color: Color(0xFF6A0DAD),
                      ),
                    ),
                    SizedBox(height: 24),
                    TextField(
                      controller: groupNameController,
                      decoration: InputDecoration(
                        labelText: "Tên nhóm",
                        prefixIcon: Icon(Icons.group, color: Color(0xFF6A0DAD)),
                      ),
                    ),
                    SizedBox(height: 16),
                    TextField(
                      controller: descriptionController,
                      decoration: InputDecoration(
                        labelText: "Mô tả (tuỳ chọn)",
                        prefixIcon: Icon(
                          Icons.description,
                          color: Color(0xFF6A0DAD),
                        ),
                      ),
                      maxLines: 2,
                    ),
                    SizedBox(height: 16),
                    // Nút mở danh sách bạn bè để chọn
                    Align(
                      alignment: Alignment.centerLeft,
                      child: ElevatedButton.icon(
                        onPressed: _showFriendsBottomSheet,
                        icon: Icon(Icons.person_add),
                        label: Text("Chọn bạn bè"),
                      ),
                    ),
                    SizedBox(height: 16),
                    // Hiển thị danh sách bạn bè đã chọn
                    if (selectedFriends.isNotEmpty)
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children:
                            selectedFriends.map((friend) {
                              return Chip(
                                avatar: CircleAvatar(
                                  backgroundImage: NetworkImage(
                                    friend.avatarUrl,
                                  ),
                                ),
                                label: Text(friend.name),
                                deleteIcon: Icon(Icons.close, size: 18),
                                onDeleted: () => _removeFriend(friend),
                                backgroundColor: Color(0xFFE0BBE4),
                              );
                            }).toList(),
                      ),
                    SizedBox(height: 16),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Color(0xFFE0BBE4),
                          child: Icon(Icons.photo, color: Color(0xFF6A0DAD)),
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

                          Group newGroup = Group(
                            id:
                                DateTime.now().millisecondsSinceEpoch
                                    .toString(),
                            name: name,
                            description: descriptionController.text.trim(),
                            members: List<Friend>.from(selectedFriends),
                          );

                          setState(() {
                            createdGroups.add(newGroup);
                          });

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                "Nhóm '$name' đã được tạo với ${selectedFriends.length} bạn bè!",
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
