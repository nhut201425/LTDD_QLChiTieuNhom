class Friend {
  final String name;
  final String email;
  final String avatarUrl;
  double paymentFactor; // Hệ số thanh toán

  Friend({
    required this.name,
    required this.email,
    required this.avatarUrl,
    this.paymentFactor = 1.0, // Mặc định là 1 (chia đều)
  });
}
