import 'package:flutter/material.dart';
import '../models/group.dart';
import '../models/friend.dart';
import 'package:intl/intl.dart';


// void main() {
//   runApp(PaymentPageScreen());
// }

class PaymentPageScreen extends StatelessWidget {
  final Group sampleGroup = Group(
    id: 'group1',
    name: 'Nhóm Du Lịch',
    members: [
      Friend(
        name: 'An',
        email: 'an@example.com',
        avatarUrl: '',
        paymentFactor: 0,
      ),
      Friend(
        name: 'Bình',
        email: 'binh@example.com',
        avatarUrl: '',
        paymentFactor: 1,
      ),
      Friend(
        name: 'Cường',
        email: 'cuong@example.com',
        avatarUrl: '',
        paymentFactor: 2,
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chi Tiêu Nhóm',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 1,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          labelStyle: TextStyle(color: Colors.black),
          border: OutlineInputBorder(),
        ),
        textTheme: TextTheme(bodyMedium: TextStyle(color: Colors.black)),
      ),
      home: PaymentPage(group: sampleGroup),
    );
  }
}

class PaymentPage extends StatefulWidget {
  final Group group;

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

    Map<Friend, double> paymentShare = widget.group.calculatePaymentShare(
      totalAmount,
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Chi Phí Thanh Toán"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children:
                paymentShare.entries.map((entry) {
                  return ListTile(
                    title: Text(entry.key.name),
                    subtitle: Text(
                      "Phần chi trả: ${formatCurrency(entry.value)}",
                    ),
                  );
                }).toList(),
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
  }

  void _formatTotalAmount(String value) {
    int caretPosition = totalAmountController.selection.start;
    int digitsBeforeCaret = 0;
    for (int i = 0; i < caretPosition; i++) {
      if (RegExp(r'\d').hasMatch(value[i])) {
        digitsBeforeCaret++;
      }
    }

    String digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      totalAmountController.value = TextEditingValue(text: '');
      return;
    }

    double number = double.parse(digits);
    String formatted = currencyFormat.format(number);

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
      appBar: AppBar(title: Text("Thanh Toán")),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('image/background.png'),
            fit: BoxFit.cover,
          ),
        ),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: totalAmountController,
              keyboardType: TextInputType.number,
              onChanged: _formatTotalAmount,
              decoration: InputDecoration(
                labelText: "Tổng số tiền",
                prefixIcon: Icon(Icons.attach_money),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _calculatePayments,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue, // Nền xanh
                foregroundColor: Colors.white, // Chữ trắng
              ),
              child: Text("Tính toán chi phí"),
            ),

            SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: widget.group.members.length,
                itemBuilder: (context, index) {
                  Friend member = widget.group.members[index];
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.grey.shade300,
                        child: Icon(Icons.person, color: Colors.black54),
                      ),
                      title: Text(member.name),
                      subtitle: Text(
                        "Hệ số thanh toán: ${member.paymentFactor}",
                      ),
                      trailing: IconButton(
                        icon: Icon(Icons.edit),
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
    double currentFactor = member.paymentFactor;
    return showDialog<double>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text("Chỉnh sửa hệ số thanh toán"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    member.name,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: Icon(Icons.remove_circle_outline, size: 30),
                        onPressed: () {
                          if (currentFactor > 0) {
                            setState(() {
                              currentFactor -= 1;
                            });
                          }
                        },
                      ),
                      SizedBox(width: 20),
                      Text(
                        currentFactor.toStringAsFixed(1),
                        style: TextStyle(fontSize: 24),
                      ),
                      SizedBox(width: 20),
                      IconButton(
                        icon: Icon(Icons.add_circle_outline, size: 30),
                        onPressed: () {
                          setState(() {
                            currentFactor += 1;
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text("Hủy"),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context, currentFactor);
                  },
                  child: Text("Lưu"),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
