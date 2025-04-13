import 'package:app_quan_ly_chi_tieu_nhom/view/lichsuthanhtoan_nhom.dart';
import 'package:app_quan_ly_chi_tieu_nhom/view/thongtincanhan.dart';
import 'package:flutter/material.dart';

class GroupApp extends StatelessWidget {
  const GroupApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: GroupInfoPage(),
    );
  }
}

class Member {
  final String name;
  final String role;
  double spending;

  Member({required this.name, required this.role, required this.spending});
}

class GroupInfoPage extends StatefulWidget {
  const GroupInfoPage({super.key});

  @override
  State<GroupInfoPage> createState() => _GroupInfoPageState();
}

class _GroupInfoPageState extends State<GroupInfoPage> {
  List<Member> members = [
    Member(name: 'An', role: 'Quản trị', spending: 1500000),
    Member(name: 'Bình', role: 'Thành viên', spending: 1200000),
    Member(name: 'Cường', role: 'Thành viên', spending: 800000),
    Member(name: 'Eva', role: 'Thành viên', spending: 1700000),
  ];

  void _showOptions(Member member) {
    showModalBottomSheet(
      context: context,
      builder:
          (context) => Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.person),
                title: const Text('Thông tin cá nhân'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ProfileScreen()),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.history),
                title: const Text('Lịch sử thanh toán'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PaymentHistoryPageScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
    );
  }

  void _showAddMemberDialog() {
    final nameController = TextEditingController();
    String selectedRole = 'Thành viên';

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Thêm thành viên'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Tên thành viên',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedRole,
                  items:
                      ['Thành viên', 'Quản trị']
                          .map(
                            (role) => DropdownMenuItem(
                              value: role,
                              child: Text(role),
                            ),
                          )
                          .toList(),
                  onChanged: (value) {
                    if (value != null) selectedRole = value;
                  },
                  decoration: const InputDecoration(
                    labelText: 'Vai trò',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Hủy'),
              ),
              TextButton(
                onPressed: () {
                  if (nameController.text.trim().isNotEmpty) {
                    setState(() {
                      members.add(
                        Member(
                          name: nameController.text.trim(),
                          role: selectedRole,
                          spending: 0,
                        ),
                      );
                    });
                  }
                  Navigator.pop(context);
                },
                child: const Text('Thêm'),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông tin nhóm'),
        backgroundColor: Colors.teal,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add),
            tooltip: 'Thêm thành viên',
            onPressed: _showAddMemberDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.teal.shade50,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                CircleAvatar(
                  radius: 40,
                  backgroundImage: AssetImage('image/background.png'),
                ),
                SizedBox(height: 10),
                Text(
                  'Nhóm Bạn Thân',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: members.length,
              itemBuilder: (context, index) {
                final member = members[index];
                final isAdmin = member.role == 'Quản trị';

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          isAdmin ? Colors.teal : Colors.grey.shade400,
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
          ),
        ],
      ),
    );
  }
}
