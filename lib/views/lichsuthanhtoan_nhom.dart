import 'package:app_ql_chi_tieu_nhom/models/chitietchitieu.dart';
import 'package:app_ql_chi_tieu_nhom/models/chitieu.dart';
import 'package:app_ql_chi_tieu_nhom/models/nguoidung.dart';
import 'package:app_ql_chi_tieu_nhom/provider/UserProvider.dart';
import 'package:app_ql_chi_tieu_nhom/views/mark_payment_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../database/chitieu_db_helper.dart';
import '../database/chitietchitieu_db_helper.dart';
import '../database/nguoidung_db_helper.dart';

class PaymentHistoryPageScreen extends StatefulWidget {
  const PaymentHistoryPageScreen({Key? key}) : super(key: key);
  @override
  _PaymentHistoryPageState createState() => _PaymentHistoryPageState();
}

class _PaymentHistoryPageState extends State<PaymentHistoryPageScreen> {
  //NguoiDung? currentUser = Provider.of<UserProvider>(context, listen: false).currentUser;

  List<ChiTieu> chiTieuNguoiDungs = [];
  late Future<List<ChiTietChiTieu>> chiTietChiTieu;

  List<Map<String, dynamic>> transactionRecords = [];

  Future<void> loadData() async {
    NguoiDung? currentUser =
        Provider.of<UserProvider>(context, listen: false).currentUser;

    List<ChiTietChiTieu> chiTietChiTieu = await ChiTietChiTieuDBHelper()
        .getChiTietByUserId(currentUser!.id!);

    List<ChiTieu> chiTieu = [];

    for (var chitiet in chiTietChiTieu) {
      ChiTieu? ct = await ChiTieuDBHelper().getChiTieuById(chitiet.idChiTieu);
      if (ct == null) continue;
      chiTieu.add(ct);
    }

    setState(() {
      chiTieuNguoiDungs = chiTieu;
    });
  }

  final NumberFormat currencyFormat = NumberFormat.currency(
    locale: 'vi_VN',
    symbol: '',
    decimalDigits: 0,
  );

  String formatCurrency(double value) => "${currencyFormat.format(value)} VNĐ";

  String formatDate(DateTime date) =>
      DateFormat('dd/MM/yyyy HH:mm').format(date);

  @override
  void initState() {
    super.initState();
    loadData();
    //chiTietChiTieu = ChiTietChiTieuDBHelper().getAllChiTiet();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lịch sử thanh toán')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: chiTieuNguoiDungs.length,
              itemBuilder: (context, index) {
                final chiTieu = chiTieuNguoiDungs[index];
                final tien = NumberFormat.currency(
                  locale: 'vi_VN',
                  symbol: '₫',
                ).format(chiTieu.soTien);

                final ngay = DateFormat(
                  'dd/MM/yyyy',
                ).format(DateTime.parse(chiTieu.ngayChi));

                //   return FutureBuilder(
                //     future: chiTietChiTieu,
                //     builder: (context, snapshot) {
                //      return DropdownButton(items: [], onChanged: (value) {});
                //     },
                //   );
                return Card(
                  //margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 3,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.green.shade100,
                      child: Icon(Icons.payment, color: Colors.green),
                    ),
                    title: Text(
                      chiTieu.moTa,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text("Ngày: $ngay"),
                    trailing: Text(
                      tien,
                      style: TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onTap: () {
                      // Mở chi tiết hoặc chỉnh sửa chi tiêu
                    },
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.check_circle_outline),
                label: const Text("Đánh dấu thanh toán"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(fontSize: 16),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => GroupPaymentsScreen(),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildDropdown(
    String label,
    String selected,
    List<String> options,
    ValueChanged<String?> onChanged,
  ) {
    return DropdownButtonFormField<String>(
      value: options.contains(selected) ? selected : options.first,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items:
          options
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
      onChanged: onChanged,
    );
  }
}
