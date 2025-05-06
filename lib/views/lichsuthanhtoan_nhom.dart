import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/payment_transaction.dart';


// void main() {
//   runApp(PaymentHistoryPageScreen());
// }
class PaymentHistoryPageScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lịch sử thanh toán',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.green),
      home: PaymentHistoryPage(),
    );
  }
}

class PaymentHistoryPage extends StatefulWidget {
  const PaymentHistoryPage({Key? key}) : super(key: key);

  @override
  _PaymentHistoryPageState createState() => _PaymentHistoryPageState();
}

class _PaymentHistoryPageState extends State<PaymentHistoryPage> {
  final List<PaymentTransaction> allTransactions = [
    PaymentTransaction(
      payer: 'An',
      recipients: ['Bình', 'Cường'],
      amount: 50000,
      date: DateTime.now().subtract(Duration(days: 1)),
      description: 'Thanh toán bữa trưa',
      isPaid: true,
      expenseType: 'Ăn uống',
      isPaidByRecipient: {'Bình': true, 'Cường': false},
    ),
    PaymentTransaction(
      payer: 'Bình',
      recipients: ['An', 'Cường', 'Eva'],
      amount: 120000,
      date: DateTime.now().subtract(Duration(days: 2)),
      description: 'Chia tiền thuê nhà',
      isPaid: false,
      expenseType: 'Thuê nhà',
      isPaidByRecipient: {'An': false, 'Cường': true, 'Eva': true},
    ),
    PaymentTransaction(
      payer: 'Cường',
      recipients: ['An'],
      amount: 75000,
      date: DateTime.now().subtract(Duration(days: 3)),
      description: 'Thanh toán bữa tối',
      isPaid: true,
      expenseType: 'Ăn uống',
      isPaidByRecipient: {'An': true},
    ),
    PaymentTransaction(
      payer: 'Eva',
      recipients: ['An', 'Bình'],
      amount: 30000,
      date: DateTime.now().subtract(Duration(days: 4)),
      description: 'Thanh toán xe buýt',
      isPaid: false,
      expenseType: 'Đi lại',
      isPaidByRecipient: {'An': false, 'Bình': true},
    ),
  ];

  String selectedPeriod = 'Tất cả';
  String selectedUser = 'Tất cả';
  String selectedExpenseType = 'Tất cả';

  final List<String> periodOptions = ['Tất cả', 'Ngày', 'Tuần', 'Tháng', 'Năm'];
  final List<String> userOptions = ['Tất cả', 'An', 'Bình', 'Cường', 'Eva'];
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

  List<PaymentTransaction> get filteredTransactions {
    DateTime now = DateTime.now();
    return allTransactions.where((tx) {
      bool matchesPeriod = true;
      if (selectedPeriod != 'Tất cả') {
        switch (selectedPeriod) {
          case 'Ngày':
            matchesPeriod =
                tx.date.day == now.day &&
                tx.date.month == now.month &&
                tx.date.year == now.year;
            break;
          case 'Tuần':
            DateTime startOfWeek = now.subtract(
              Duration(days: now.weekday - 1),
            );
            DateTime endOfWeek = startOfWeek.add(Duration(days: 6));
            matchesPeriod =
                tx.date.isAfter(startOfWeek.subtract(Duration(days: 1))) &&
                tx.date.isBefore(endOfWeek.add(Duration(days: 1)));
            break;
          case 'Tháng':
            matchesPeriod =
                tx.date.month == now.month && tx.date.year == now.year;
            break;
          case 'Năm':
            matchesPeriod = tx.date.year == now.year;
            break;
        }
      }

      bool matchesUser = selectedUser == 'Tất cả' || tx.payer == selectedUser;

      bool matchesExpenseType =
          selectedExpenseType == 'Tất cả' ||
          tx.expenseType == selectedExpenseType;
      return matchesPeriod && matchesUser && matchesExpenseType;
    }).toList();
  }

  Map<String, double> calculateSummary() {
    double total = 0;
    double totalPaid = 0;
    double totalUnpaid = 0;
    for (var tx in filteredTransactions) {
      total += tx.amount;
      if (tx.isPaid) {
        totalPaid += tx.amount;
      } else {
        totalUnpaid += tx.amount;
      }
    }
    return {'total': total, 'totalPaid': totalPaid, 'totalUnpaid': totalUnpaid};
  }

  void showTransactionAlert(PaymentTransaction tx) {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: Text("Chi tiết thanh toán"),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("👤 Người thanh toán: ${tx.payer}"),
                  Text("📅 Ngày: ${formatDate(tx.date)}"),
                  Text("🧾 Loại chi tiêu: ${tx.expenseType}"),
                  if (tx.description.isNotEmpty)
                    Text("📝 Mô tả: ${tx.description}"),
                  SizedBox(height: 8),
                  Text(
                    "👥 Người nhận:",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  ...tx.recipients.map(
                    (r) => Text(
                      "$r: ${tx.isPaidByRecipient[r]! ? 'Đã thanh toán' : 'Chưa thanh toán'}",
                      style: TextStyle(
                        color:
                            tx.isPaidByRecipient[r]!
                                ? Colors.green
                                : Colors.red,
                      ),
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "💰 Số tiền:",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    formatCurrency(tx.amount),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepOrange,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("Đóng"),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Map<String, double> summary = calculateSummary();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Lịch sử thanh toán",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.teal,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
      ),

      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('image/background.png'),
            fit: BoxFit.cover,
          ),
        ),

        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              color: Colors.white,
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              margin: EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.insights, color: Colors.teal),
                        SizedBox(width: 8),
                        Text(
                          "Tổng hợp số liệu",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Colors.teal,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    buildSummaryRow("Tổng chi tiêu:", summary['total']!),
                    buildSummaryRow("Đã thanh toán:", summary['totalPaid']!),
                    buildSummaryRow(
                      "Chưa thanh toán:",
                      summary['totalUnpaid']!,
                    ),
                  ],
                ),
              ),
            ),

            // Bộ lọc
            Row(
              children: [
                // Bộ lọc thời gian
                // Expanded(
                //   child: Column(
                //     crossAxisAlignment: CrossAxisAlignment.start,
                //     children: [
                // Text(
                //   "Khoảng thời gian",
                //   style: TextStyle(
                //     fontWeight: FontWeight.bold,
                //     color: Colors.white,
                //   ),
                // ),
                //       SizedBox(height: 4),
                //       buildDropdown(
                //         periodOptions,
                //         selectedPeriod,
                //         (val) => setState(() => selectedPeriod = val!),
                //       ),
                //     ],
                //   ),
                // ),
                // SizedBox(width: 16),

                // Bộ lọc người dùng
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Người thanh toán",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 4),
                      buildDropdown(
                        userOptions,
                        selectedUser,
                        (val) => setState(() => selectedUser = val!),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 16),

                // Bộ lọc loại chi tiêu
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Loại chi tiêu",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 4),
                      buildDropdown(
                        expenseTypeOptions,
                        selectedExpenseType,
                        (val) => setState(() => selectedExpenseType = val!),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            SizedBox(height: 16),
            Expanded(
              child:
                  filteredTransactions.isEmpty
                      ? Center(
                        child: Text(
                          "Không có giao dịch nào",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      )
                      : ListView.builder(
                        itemCount: filteredTransactions.length,
                        itemBuilder: (context, index) {
                          PaymentTransaction tx = filteredTransactions[index];
                          return Card(
                            color: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 3,
                            margin: EdgeInsets.symmetric(vertical: 8),
                            child: ListTile(
                              contentPadding: EdgeInsets.all(16),
                              onTap: () => showTransactionAlert(tx),
                              title: Text(
                                "${tx.payer} thanh toán",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text("Ngày: ${formatDate(tx.date)}"),
                              trailing: Text(
                                formatCurrency(tx.amount),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: Colors.orange,
                                ),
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

  Widget buildDropdown(
    List<String> items,
    String selectedValue,
    Function(String?) onChanged,
  ) {
    return DropdownButtonFormField<String>(
      value: selectedValue,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
      dropdownColor: Colors.white,
      icon: Icon(Icons.arrow_drop_down, color: Colors.teal),
      onChanged: onChanged,
      items:
          items.map((item) {
            return DropdownMenuItem(value: item, child: Text(item));
          }).toList(),
    );
  }

  Widget buildSummaryRow(String label, double value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontWeight: FontWeight.bold)),
        Text(
          formatCurrency(value),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepOrange,
          ),
        ),
      ],
    );
  }
}
