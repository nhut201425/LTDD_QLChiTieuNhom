import 'friend.dart';

class Group {
  final String id;
  final String name;
  final String description;
  final List<Friend> members;

  Group({
    required this.id,
    required this.name,
    this.description = '',
    List<Friend>? members,
  }) : members = members ?? [];

  // Thêm thành viên vào nhóm
  void addMember(Friend friend) {
    if (!members.contains(friend)) {
      members.add(friend);
    }
  }

  // Xóa thành viên khỏi nhóm
  void removeMember(Friend friend) {
    members.remove(friend);
  }

  // Tính toán chi phí cho mỗi thành viên dựa trên hệ số thanh toán
  Map<Friend, double> calculatePaymentShare(double totalAmount) {
    double totalPaymentFactor = members.fold(
      0,
      (sum, member) => sum + member.paymentFactor,
    );

    Map<Friend, double> paymentShare = {};
    for (var member in members) {
      double share = (member.paymentFactor / totalPaymentFactor) * totalAmount;
      paymentShare[member] = share;
    }
    return paymentShare;
  }
}
