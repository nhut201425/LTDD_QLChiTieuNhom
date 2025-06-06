import 'package:app_ql_chi_tieu_nhom/database/db_helper.dart';
import 'package:app_ql_chi_tieu_nhom/models/nhom.dart';
import 'package:app_ql_chi_tieu_nhom/provider/UserProvider.dart';
import 'package:app_ql_chi_tieu_nhom/views/mark_payment_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class PaymentHistoryPageScreen extends StatefulWidget {
  final Groups selectedGroup;
  const PaymentHistoryPageScreen({super.key, required this.selectedGroup});
  @override
  _PaymentHistoryPageState createState() => _PaymentHistoryPageState();
}

class _PaymentHistoryPageState extends State<PaymentHistoryPageScreen> {
  late Future<List<LSThanhToanNguoiDung>> ls;

  @override
  void initState() {
    super.initState();
    ls = DatabaseHelper().getLSThanhToanNhomByID(widget.selectedGroup.id!);
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lịch sử thanh toán')),
      body: Column(
        children: [
          Expanded(
            child: FutureBuilder(
              future: ls,
              builder: (context, snapshot) {

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Lỗi: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(child: Text('Không có dữ liệu'));
                }

                return ListView.builder(
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    final chitieu = snapshot.data![index];
                    final tien = NumberFormat.currency(
                      locale: 'vi_VN',
                      symbol: '₫',
                    ).format(chitieu.soTien);

                    final ngay = DateFormat(
                      'dd/MM/yyyy',
                    ).format(DateTime.parse(chitieu.ngayTaoChiTieu));

                    return Card(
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
                          '$ngay',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [Text('Mô tả: ${chitieu.moTa}')],
                        ),
                        trailing: Text(
                          tien,
                          style: TextStyle(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onTap: () async {
                          try {
                            final chiTietList = await DatabaseHelper()
                                .getChiTietThanhToanByID(chitieu.maCT);

                            // Hiển thị Dialog
                            showDialog(
                              context: context,
                              builder: (context) {
                                return AlertDialog(
                                  title: Text("Chi tiết thanh toán"),
                                  content: SizedBox(
                                    height: 200,
                                    child: ListView.builder(
                                      itemCount: chiTietList.length,
                                      itemBuilder: (context, index) {
                                        final item = chiTietList[index];
                                        return Text(
                                          'tên: ${item.ten} -  hệ số: ${item.heSo} - số tiền: ${item.soTien.toStringAsFixed(2)}',
                                        );
                                      },
                                    ),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: Text("Đóng"),
                                    ),
                                  ],
                                );
                              },
                            );
                          } catch (e) {
                            print("Lỗi khi lấy dữ liệu: $e");
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("Đã xảy ra lỗi khi lấy dữ liệu."),
                              ),
                            );
                          }
                        },
                      ),
                    );
                  },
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

class LSThanhToanNguoiDung {
  int maNhom;
  int maCT;
  String tenNhom;
  String ngayTaoChiTieu;
  double soTien;
  String moTa;

  LSThanhToanNguoiDung({
    required this.maNhom,
    required this.maCT,
    required this.tenNhom,
    required this.ngayTaoChiTieu,
    required this.soTien,
    required this.moTa,
  });

  factory LSThanhToanNguoiDung.fromMap(Map<String, dynamic> map) {
    return LSThanhToanNguoiDung(
      maNhom: map['MaNhom'],
      maCT: map['MaCT'],
      tenNhom: map['TenNhom'],
      ngayTaoChiTieu: map['NgayTaoChiTieu'],
      soTien: map['SoTien'],
      moTa: map['MoTa'],
    );
  }
}

class ChiTietThanhToan {
  String ten;
  double heSo;
  double soTien;

  ChiTietThanhToan({
    required this.ten,
    required this.heSo,
    required this.soTien,
  });

  factory ChiTietThanhToan.fromMap(Map<String, dynamic> map) {
    return ChiTietThanhToan(
      ten: map['ten'] ?? 'tên bị null',
      heSo: map['heSo'],
      soTien: double.parse(map['soTien'].toString()),
    );
  }
}


