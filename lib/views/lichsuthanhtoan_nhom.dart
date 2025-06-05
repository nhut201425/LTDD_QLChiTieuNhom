import 'package:app_ql_chi_tieu_nhom/views/mark_payment_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/chitieu_db_helper.dart';
import '../database/chitietchitieu_db_helper.dart';
import '../database/nguoidung_db_helper.dart';

class PaymentHistoryPageScreen extends StatefulWidget {
  const PaymentHistoryPageScreen({Key? key}) : super(key: key);
  @override
  _PaymentHistoryPageState createState() => _PaymentHistoryPageState();
}

class _PaymentHistoryPageState extends State<PaymentHistoryPageScreen> {
  List<Map<String, dynamic>> transactionRecords = [];

  String selectedPeriod = 'Tất cả';
  String selectedUser = 'Tất cả';
  String selectedExpenseType = 'Tất cả';

  final List<String> periodOptions = ['Tất cả', 'Ngày', 'Tuần', 'Tháng', 'Năm'];
  List<String> userOptions = ['Tất cả'];
  final List<String> expenseTypeOptions = [
    'Tất cả',
    'Ăn uống',
    'Đi lại',
    'Thuê nhà',
    'Khác',
  ];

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
    fetchData();
  }

  Future<void> fetchData() async {
    final chiTieus = await ChiTieuDBHelper().getAllChiTieu();
    List<Map<String, dynamic>> records = [];
    Set<String> userSet = {'Tất cả'};

    for (var chiTieu in chiTieus) {
      final chiTietList = await ChiTietChiTieuDBHelper().getChiTietByChiTieuId(
        chiTieu.id!,
      );
      final tenNguoiTao = await NguoiDungDBHelper().getTenNguoiDungById(
        chiTieu.nguoiThanhToan!,
      );

      for (var ct in chiTietList) {
        final tenNguoiNhan = await NguoiDungDBHelper().getTenNguoiDungById(
          ct.uId,
        );

        records.add({
          'nguoiTao': tenNguoiTao,
          'nguoiNhan': tenNguoiNhan,
          'soTien': chiTieu.soTien,
          'ngayChi': chiTieu.ngayChi,
          'moTa': chiTieu.moTa,
          //'loaiChiTieu': 'Khác', // Nếu cần thêm loại chi tiêu
          'trangThai': ct.trangThai,
        });

        userSet.add(tenNguoiTao);
        userSet.add(tenNguoiNhan);
      }
    }

    setState(() {
      transactionRecords = records;
      userOptions = userSet.toList();
    });
  }

  List<Map<String, dynamic>> get filteredRecords {
    return transactionRecords.where((record) {
      final userMatch =
          selectedUser == 'Tất cả' ||
          record['nguoiTao'] == selectedUser ||
          record['nguoiNhan'] == selectedUser;
      // final typeMatch = selectedExpenseType == 'Tất cả' || record['loaiChiTieu'] == selectedExpenseType;
      return userMatch; // Tạm thời bỏ lọc loại chi tiêu nếu chưa có
    }).toList();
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
                    ),
                  ],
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
                    builder: (context) =>  GroupPaymentsScreen(), 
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

  Widget buildFilters() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Expanded(
            child: buildDropdown('Người dùng', selectedUser, userOptions, (
              value,
            ) {
              setState(() {
                selectedUser = value!;
              });
            }),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: buildDropdown(
              'Loại chi',
              selectedExpenseType,
              expenseTypeOptions,
              (value) {
                setState(() {
                  selectedExpenseType = value!;
                });
              },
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
