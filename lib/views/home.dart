import 'dart:io';
import 'package:app_ql_chi_tieu_nhom/provider/nhom_provider.dart';
import 'package:app_ql_chi_tieu_nhom/views/lichsuthanhtoan_caNhan.dart';
import 'package:app_ql_chi_tieu_nhom/views/thanhtoan_caNhan.dart';
import 'package:app_ql_chi_tieu_nhom/views/thongtincanhan.dart';
import 'package:app_ql_chi_tieu_nhom/views/create_group_page.dart';
import 'package:app_ql_chi_tieu_nhom/provider/UserProvider.dart';
import 'package:app_ql_chi_tieu_nhom/views/thongtinnhom.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
<<<<<<< HEAD
import '../models/nguoidung.dart';
=======
import 'package:app_ql_chi_tieu_nhom/views/thongbao.dart';
import 'package:app_ql_chi_tieu_nhom/database/db_helper.dart';
>>>>>>> 83330184000dffa4fa979d28eaa9e02413e06887

class Home extends StatefulWidget {
  const Home({super.key});
  
  @override
  State<Home> createState() => _HomeState();
}

class ListItem extends StatelessWidget {
  final String groupName;
  final String? avatarPath; // Ảnh đại diện nhóm có thể null
  final VoidCallback onTap; // thêm callback onTap

  const ListItem({
    super.key,
    required this.groupName,
    this.avatarPath,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget imageWidget;

    if (avatarPath != null && avatarPath!.isNotEmpty) {
      if (avatarPath!.startsWith('http')) {
        // Ảnh từ URL mạng
        imageWidget = Image.network(
          avatarPath!,
          width: 100,
          height: 100,
          fit: BoxFit.cover,
          errorBuilder:
              (context, error, stackTrace) => Image.asset(
                'image/placeholder.jpg',
                width: 100,
                height: 100,
                fit: BoxFit.cover,
              ),
        );
      } else {
        // Ảnh từ file local
        imageWidget = Image.file(
          File(avatarPath!),
          width: 100,
          height: 100,
          fit: BoxFit.cover,
          errorBuilder:
              (context, error, stackTrace) => Image.asset(
                'image/placeholder.jpg',
                width: 100,
                height: 100,
                fit: BoxFit.cover,
              ),
        );
      }
    } else {
      // Không có ảnh thì dùng placeholder
      imageWidget = Image.asset(
        'image/placeholder.jpg',
        width: 100,
        height: 100,
        fit: BoxFit.cover,
      );
    }
    // bọc GestureDetector
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withAlpha((0.3 * 255).toInt()),
                spreadRadius: 2,
                blurRadius: 5,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(10),
                  bottomLeft: Radius.circular(10),
                ),
                child: imageWidget,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Text(
                    groupName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeState extends State<Home> {
  int _selectedIndex = 1;
  int unreadCount = 0; // Hoặc giá trị thực nếu bạn có.

  

  int? soNo;
  void _loadSoNo() async {
  final user = Provider.of<UserProvider>(context, listen: false).currentUser;
  if (user != null) {
    int count = await DatabaseHelper().countKhoanNoCuaNguoiDung(user.id!);
    setState(() {
      soNo = count;
      print("Số nợ: $count");

    });
  }
}

  @override
  @override
void initState() {
  super.initState();
  _loadSoNo();
  
  
  Future.microtask(() async {
    if (mounted) {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final userId = userProvider.currentUser?.id;
      if (userId != null) {
        await Provider.of<GroupProvider>(
          context,
          listen: false,
        ).loadGroups(userId: userId);
      }
    }
  });
}


  void onItemTapped(int index) {
    final currentUser =
        Provider.of<UserProvider>(context, listen: false).currentUser;

    if (index == 1) {
      // Trang chủ
      setState(() {
        _selectedIndex = index;
      });
    } else if (index == 0) {
      // Tra cứu nợ
      Navigator.push(
        context,
<<<<<<< HEAD
        MaterialPageRoute(builder: (context) => PaymentHistoryScreen(nguoiDung: _currentUser!),),
=======
        MaterialPageRoute(builder: (context) => PaymentHistoryScreen()),
>>>>>>> 83330184000dffa4fa979d28eaa9e02413e06887
      );
    } else if (index == 2) {
      // Thanh toán
      if (currentUser != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PaymentScreen(nguoiDung: currentUser),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không tìm thấy thông tin người dùng')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final groupProvider = Provider.of<GroupProvider>(context);
    final groups = groupProvider.groups;

    return Scaffold(
     appBar: AppBar(
        title: const Text('Nhóm của tôi'),
        backgroundColor: const Color.fromARGB(255, 112, 164, 206),
        actions: [
  // Badge thông báo
  Padding(
    padding: const EdgeInsets.only(right: 16.0),
    child: Stack(
      alignment: Alignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.notifications),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => NotificationScreen()),
            );
          },
        ),
        if (soNo != null && soNo! > 0)
          Positioned(
            right: 6,
            top: 6,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(10),
              ),
              constraints: const BoxConstraints(
                minWidth: 16,
                minHeight: 16,
              ),
              child: Text(
                '$soNo',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    ),
  ),

  // Avatar người dùng
  Padding(
    padding: const EdgeInsets.only(right: 16.0),
    child: GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const ProfileScreen(nguoiDung: null),
          ),
        );
      },
      child: const CircleAvatar(
        backgroundImage: AssetImage('image/placeholder.jpg'),
        radius: 18,
      ),
    ),
  ),
],

        ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => CreateGroupPageScreen()),
          );
        },
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body:
          groups.isEmpty
              ? const Center(child: Text("Không có nhóm nào"))
              : ListView.builder(
                itemCount: groups.length,
                itemBuilder: (context, index) {
                  final group = groups[index];
                  return ListItem(
                    groupName: group.name,
                    avatarPath: group.avatarPath,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => GroupInfoPage(group: group),
                        ),
                      );
                      if (!mounted) return;
                      final userProvider = Provider.of<UserProvider>(
                        context,
                        listen: false,
                      );
                      final userId = userProvider.currentUser?.id;
                      if (userId != null) {
                        await Provider.of<GroupProvider>(
                          context,
                          listen: false,
                        ).loadGroups(userId: userId);
                      }
                    },
                  );
                },
              ),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.money), label: 'Tra cứu nợ'),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Trang chủ'),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Thanh toán',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blue,
        onTap: onItemTapped,
      ),
    );
  }
}
