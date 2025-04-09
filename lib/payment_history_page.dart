import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'payment_transaction.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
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

  @override
  Widget build(BuildContext context) {
    Map<String, double> summary = calculateSummary();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Lịch sử thanh toán",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: const Color.fromARGB(255, 6, 232, 14),
          ),
        ),
        centerTitle: true,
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
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              color: Colors.white.withOpacity(0.9),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              margin: EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    Text(
                      "Tổng hợp số liệu",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF6A0DAD),
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 8),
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
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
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
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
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
                            color: Colors.white.withOpacity(0.9),
                            margin: EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              contentPadding: EdgeInsets.all(12),
                              title: Text(
                                tx.description,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF6A0DAD),
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: 4),
                                  Text(
                                    "Người thanh toán: ${tx.payer}",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  Text(
                                    "Người nhận: ${tx.recipients.join(', ')}",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    "Ngày: ${formatDate(tx.date)}",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black54,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    "Trạng thái thanh toán:",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  ...tx.recipients.map((recipient) {
                                    return Text(
                                      "${recipient}: ${tx.isPaidByRecipient[recipient]! ? 'Đã thanh toán' : 'Chưa thanh toán'}",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color:
                                            tx.isPaidByRecipient[recipient]!
                                                ? Colors.green
                                                : Colors.red,
                                      ),
                                    );
                                  }).toList(),
                                ],
                              ),
                              trailing: Text(
                                formatCurrency(tx.amount),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.deepOrange,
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
        contentPadding: EdgeInsets.symmetric(horizontal: 5, vertical: 4),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onChanged: onChanged,
      items:
          items.map((item) {
            return DropdownMenuItem(
              value: item,
              child: Text(
                item,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            );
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
