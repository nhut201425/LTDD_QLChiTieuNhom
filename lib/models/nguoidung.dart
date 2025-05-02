class NguoiDung {
  int? id;
  String hoTen;
  String email;
  String matKhau;
  String soTaiKhoan;
  String nganHang;
  String? avatar;

  NguoiDung({
    this.id,
    required this.hoTen,
    required this.email,
    required this.matKhau,
    required this.soTaiKhoan,
    required this.nganHang,
    this.avatar,
  });

  factory NguoiDung.fromMap(Map<String, dynamic> map) {
    return NguoiDung(
      id: map['id'],
      hoTen: map['HoTen'],
      email: map['Email'],
      matKhau: map['MatKhau'],
      soTaiKhoan: map['SoTaiKhoan'],
      nganHang: map['NganHang'],
      avatar: map['Avatar'],
    );
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'hoTen': hoTen,
      'email': email,
      'matKhau': matKhau,
      'soTaiKhoan': soTaiKhoan,
      'nganHang': nganHang,
      'avatar': avatar,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  @override
  String toString() {
    return 'NguoiDung(id: $id, hoTen: $hoTen, Email: $email,, matKhau: $matKhau, soTaiKhoan: $soTaiKhoan, nganHang: $nganHang, avatar: $avatar)';
  }
}
