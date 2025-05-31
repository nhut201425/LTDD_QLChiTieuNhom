import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/chitietchitieu_db_helper.dart';
import '../models/debt.dart';
import '../provider/UserProvider.dart';

class UserDebtsPage extends StatefulWidget {
  const UserDebtsPage({Key? key}) : super(key: key);

  @override
  State<UserDebtsPage> createState() => _UserDebtsPageState();
}

class _UserDebtsPageState extends State<UserDebtsPage> {
  late Future<List<Debt>> _debtsFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user = Provider.of<UserProvider>(context, listen: false).currentUser;
    if (user != null) {
      _debtsFuture = ChiTietChiTieuDBHelper().getKhoanNoCuaNguoiDung(user.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = Provider.of<UserProvider>(context).currentUser;

    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: Text('Không tìm thấy người dùng')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Khoản nợ của tôi')),
      body: FutureBuilder<List<Debt>>(
        future: _debtsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }

          final debts = snapshot.data ?? [];

          if (debts.isEmpty) {
            return const Center(child: Text('Bạn không có khoản nợ nào.'));
          }

          return ListView.builder(
            itemCount: debts.length,
            itemBuilder: (context, index) {
              final debt = debts[index];

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  title: Text(debt.moTaChiTieu),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text('Phải trả: ${debt.soTienPhaiTra.toStringAsFixed(0)} VND'),
                      Text('Ngày chi: ${debt.ngayChi}'),
                      Text('Trạng thái: ${debt.trangThai}'),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
