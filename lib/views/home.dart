import 'package:app_ql_chi_tieu_nhom/provider/nhom_provider.dart';
import 'package:app_ql_chi_tieu_nhom/views/lichsuthanhtoan_caNhan.dart';
import 'package:app_ql_chi_tieu_nhom/views/thanhtoan_caNhan.dart';
import 'package:app_ql_chi_tieu_nhom/views/thongtincanhan.dart';
import 'package:app_ql_chi_tieu_nhom/views/create_group_page.dart';
import 'package:app_ql_chi_tieu_nhom/provider/UserProvider.dart';
import 'package:app_ql_chi_tieu_nhom/views/thongtinnhom.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/nguoidung.dart';

class Home extends StatefulWidget {
  const Home({super.key});
  
  @override
  State<Home> createState() => _HomeState();
}

class ListItem extends StatelessWidget {
  final String groupName;
  final VoidCallback onTap;   // thêm callback onTap

  const ListItem({super.key, required this.groupName, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(   // bọc GestureDetector
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.3),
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
                child: Image.asset(
                  'image/placeholder.jpg',
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Text(
                    groupName,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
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

  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
      Provider.of<GroupProvider>(context, listen: false).loadGroups());
  }

  void _onItemTapped(int index) {
    final _currentUser = Provider.of<UserProvider>(context, listen: false).currentUser;
    if (index == 1) {
      setState(() {
        _selectedIndex = index;
      });
    } else if (index == 0) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => PaymentHistoryScreen(nguoiDung: _currentUser!),),
      );
    } else if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => PaymentScreen(nguoiDung: _currentUser!),),
      );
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
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProfileScreen()),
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

      body: groups.isEmpty
          ? const Center(child: Text("Không có nhóm nào"))
          : ListView.builder(
              itemCount: groups.length,
        itemBuilder: (context, index) {
          final group = groups[index];
          return ListItem(
            groupName: group.name,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => GroupInfoPage(group: group),
                ),
              );
            },
          );
        },
      ),

      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.money),
            label: 'Tra cứu nợ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Trang chủ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Thanh toán',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blue,
        onTap: _onItemTapped,
      ),
    );
  }
}
