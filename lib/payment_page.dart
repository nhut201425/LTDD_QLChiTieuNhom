import 'package:flutter/material.dart';
import 'group.dart';
import 'friend.dart';
import 'package:intl/intl.dart'; // để định dạng số tiền

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  // Tạo dữ liệu nhóm mẫu
  final Group sampleGroup = Group(
    id: 'group1',
    name: 'Nhóm Du Lịch',
    members: [
      Friend(
        name: 'An',
        email: 'an@example.com',
        avatarUrl: '',
        paymentFactor: 1,
      ),
      Friend(
        name: 'Bình',
        email: 'binh@example.com',
        avatarUrl: '',
        paymentFactor: 1.5,
      ),
      Friend(
        name: 'Cường',
        email: 'cuong@example.com',
        avatarUrl: '',
        paymentFactor: 0.5,
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chi Tiêu Nhóm',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.green),
      home: PaymentPage(group: sampleGroup),
    );
  }
}

class PaymentPage extends StatefulWidget {
  final Group group; // Nhóm cần thanh toán

  PaymentPage({required this.group});

  @override
  _PaymentPageState createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final TextEditingController totalAmountController = TextEditingController();
  final NumberFormat currencyFormat = NumberFormat.currency(
    locale: 'vi_VN',
    symbol: '',
    decimalDigits: 0,
  );

  @override
  void dispose() {
    totalAmountController.dispose();
    super.dispose();
  }

  // Hàm định dạng số tiền: ví dụ 10000 -> 10.000 VNĐ
  String formatCurrency(double value) {
    return "${currencyFormat.format(value)} VNĐ";
  }

  void _calculatePayments() {
    double totalAmount =
        double.tryParse(totalAmountController.text.replaceAll('.', '')) ?? 0;
    if (totalAmount <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Vui lòng nhập số tiền hợp lệ")));
      return;
    }

    // Tính toán phần chia chi phí
    Map<Friend, double> paymentShare = widget.group.calculatePaymentShare(
      totalAmount,
    );

    // Hiển thị kết quả
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white.withOpacity(0.95),
          title: Text(
            "Chi Phí Thanh Toán",
            style: TextStyle(
              color: Color(0xFF6A0DAD),
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children:
                paymentShare.entries.map((entry) {
                  return ListTile(
                    title: Text(
                      entry.key.name,
                      style: TextStyle(color: Colors.black87),
                    ),
                    subtitle: Text(
                      "Phần chi trả: ${formatCurrency(entry.value)}",
                      style: TextStyle(color: Colors.black54),
                    ),
                  );
                }).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Đóng", style: TextStyle(color: Colors.deepOrange)),
            ),
          ],
        );
      },
    );
  }

  // Cập nhật định dạng khi nhập số tiền (thêm dấu chấm phân cách hàng nghìn)
  void _formatTotalAmount(String value) {
    // Tính số lượng chữ số (digit) có trước vị trí con trỏ hiện tại trong chuỗi gốc
    int caretPosition = totalAmountController.selection.start;
    int digitsBeforeCaret = 0;
    for (int i = 0; i < caretPosition; i++) {
      if (RegExp(r'\d').hasMatch(value[i])) {
        digitsBeforeCaret++;
      }
    }

    // Lấy chuỗi số thuần túy
    String digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      totalAmountController.value = TextEditingValue(text: '');
      return;
    }

    double number = double.parse(digits);
    String formatted = currencyFormat.format(number);

    // Xác định vị trí con trỏ mới trong chuỗi định dạng dựa trên số chữ số đã đếm được
    int newCaretPosition = 0;
    int digitCount = 0;
    for (int i = 0; i < formatted.length; i++) {
      if (RegExp(r'\d').hasMatch(formatted[i])) {
        digitCount++;
      }
      if (digitCount >= digitsBeforeCaret) {
        newCaretPosition = i + 1;
        break;
      }
    }
    if (newCaretPosition > formatted.length) {
      newCaretPosition = formatted.length;
    }

    totalAmountController.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: newCaretPosition),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar theo phong cách Eva Unit-01
      appBar: AppBar(
        title: Text(
          "Thanh Toán",
          style: TextStyle(
            color: Colors.deepOrange,
            fontWeight: FontWeight.bold,
          ),
        ),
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
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Nhập tổng số tiền với định dạng số có dấu phân cách
            TextField(
              controller: totalAmountController,
              keyboardType: TextInputType.number,
              onChanged: _formatTotalAmount,
              decoration: InputDecoration(
                labelText: "Tổng số tiền",
                labelStyle: TextStyle(
                  color: Colors.deepOrange,
                  fontWeight: FontWeight.bold,
                ),
                prefixIcon: Icon(Icons.attach_money, color: Colors.deepOrange),
                filled: true,
                fillColor: Colors.white.withOpacity(0.9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _calculatePayments,
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                backgroundColor: Color(0xFF6A0DAD),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                "Tính toán chi phí",
                style: TextStyle(fontSize: 16, color: Colors.deepOrange),
              ),
            ),
            SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: widget.group.members.length,
                itemBuilder: (context, index) {
                  Friend member = widget.group.members[index];
                  return Card(
                    color: Colors.white.withOpacity(0.9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    margin: EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundImage:
                            member.avatarUrl.isNotEmpty
                                ? NetworkImage(member.avatarUrl)
                                : null,
                        child:
                            member.avatarUrl.isEmpty
                                ? Icon(Icons.person, color: Color(0xFF6A0DAD))
                                : null,
                        backgroundColor: Colors.grey.shade200,
                      ),
                      title: Text(
                        member.name,
                        style: TextStyle(
                          color: Color(0xFF6A0DAD),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        "Hệ số thanh toán: ${member.paymentFactor}",
                      ),
                      trailing: IconButton(
                        icon: Icon(Icons.edit, color: Color(0xFF6A0DAD)),
                        onPressed: () async {
                          double? newFactor = await _editPaymentFactor(member);
                          if (newFactor != null) {
                            setState(() {
                              member.paymentFactor = newFactor;
                            });
                          }
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<double?> _editPaymentFactor(Friend member) {
    TextEditingController factorController = TextEditingController(
      text: member.paymentFactor.toString(),
    );
    return showDialog<double>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white.withOpacity(0.95),
          title: Text(
            "Chỉnh sửa hệ số thanh toán",
            style: TextStyle(
              color: Color(0xFF6A0DAD),
              fontWeight: FontWeight.bold,
            ),
          ),
          content: TextField(
            controller: factorController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: "Hệ số thanh toán",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                double? newFactor = double.tryParse(factorController.text);
                if (newFactor != null && newFactor > 0) {
                  Navigator.pop(context, newFactor);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Hệ số thanh toán không hợp lệ")),
                  );
                }
              },
              child: Text("Lưu", style: TextStyle(color: Colors.deepOrange)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Hủy", style: TextStyle(color: Colors.deepOrange)),
            ),
          ],
        );
      },
    );
  }
}
