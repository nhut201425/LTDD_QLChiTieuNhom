class PaymentTransaction {
  final String payer;
  final List<String> recipients;
  final double amount;
  final DateTime date;
  final String description;
  final bool isPaid;
  final String expenseType;
  final Map<String, bool> isPaidByRecipient;

  PaymentTransaction({
    required this.payer,
    required this.recipients,
    required this.amount,
    required this.date,
    required this.description,
    required this.isPaid,
    required this.expenseType,
    required this.isPaidByRecipient,
  });
}