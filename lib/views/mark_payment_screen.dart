import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app_ql_chi_tieu_nhom/models/debt.dart';
import 'package:app_ql_chi_tieu_nhom/database/chitietchitieu_db_helper.dart';
import 'package:app_ql_chi_tieu_nhom/database/chitieu_db_helper.dart';
import 'package:app_ql_chi_tieu_nhom/provider/UserProvider.dart';

class GroupPaymentsScreen extends StatefulWidget {
  const GroupPaymentsScreen({Key? key}) : super(key: key);

  @override
  State<GroupPaymentsScreen> createState() => _GroupPaymentsScreenState();
}

class _GroupPaymentsScreenState extends State<GroupPaymentsScreen> {
  int? selectedChiTieuId;
  List<Debt> debts = [];
  List<Map<String, dynamic>> chiTieus = [];

  Future<void> _fetchChiTieuList() async {
    final list = await ChiTieuDBHelper().getAllChiTieu();
    setState(() {
      chiTieus = list.map((ct) => {
        'id': ct.id,
        'moTa': ct.moTa,
        'ngayChi': ct.ngayChi,
        'nguoiThanhToan': ct.nguoiThanhToan,
      }).toList();
    });
  }


  Future<void> _fetchDebtsForChiTieu(int idChiTieu) async {
    final result = await ChiTietChiTieuDBHelper().getDebtsByChiTieuId(idChiTieu);
    setState(() {
      selectedChiTieuId = idChiTieu;
      debts = result;
    });
  }

  Future<void> _markAsPaid(int userId, int idChiTieu) async {
    await ChiTietChiTieuDBHelper().updateTrangThai(userId, idChiTieu, "Đã thanh toán");
    await _fetchDebtsForChiTieu(idChiTieu);
  }

  int? getNguoiThanhToan() {
    final selected = chiTieus.firstWhere(
      (ct) => ct['id'] == selectedChiTieuId,
      orElse: () => {},
    );
    return selected['nguoiThanhToan'];
  }


  @override
  void initState() {
    super.initState();
    _fetchChiTieuList();
  }

  @override
  Widget build(BuildContext context) {
    final userMap = {
      for (var u in Provider.of<UserProvider>(context).users) u.id!: u.hoTen,
    };

    final currentUserId = Provider.of<UserProvider>(context).currentUser?.id;


    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý thanh toán nhóm')),
      body: Column(
        children: [
          DropdownButton<int>(
            hint: const Text('Chọn giao dịch'),
            value: selectedChiTieuId,
            isExpanded: true,
            items: chiTieus.map((item) {
              return DropdownMenuItem<int>(
                value: item['id'],
                child: Text('${item['moTa']} - ${item['ngayChi']}'),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) _fetchDebtsForChiTieu(value);
            },
          ),
          Expanded(
            child: debts.isEmpty
                ? const Center(child: Text('Không có khoản nợ nào'))
                : ListView.builder(
                    itemCount: debts.length,
                    itemBuilder: (context, index) {
                      final debt = debts[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: ListTile(
                          title: Text(userMap[debt.userId] ?? 'Người dùng ${debt.userId}'),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Phải trả: ${debt.soTienPhaiTra.toStringAsFixed(0)} VND'),
                              Text('Trạng thái: ${debt.trangThai}'),
                            ],
                          ),
                          trailing: debt.trangThai != 'Đã thanh toán'
                              ? (currentUserId == getNguoiThanhToan()
                                  ? ElevatedButton(
                                      onPressed: () => _markAsPaid(debt.userId, debt.idChiTieu),
                                      child: const Text('Xác nhận'),
                                    )
                                  : null)
                              : const Icon(Icons.check_circle, color: Colors.green),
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
