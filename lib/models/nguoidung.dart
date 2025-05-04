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

  // fromMap: Dùng cho SQLite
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

  // toMap: Dùng cho SQLite
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'HoTen': hoTen,
      'Email': email,
      'MatKhau': matKhau,
      'SoTaiKhoan': soTaiKhoan,
      'NganHang': nganHang,
      'Avatar': avatar,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  // fromJson: Dùng cho API hoặc SharedPreferences
  factory NguoiDung.fromJson(Map<String, dynamic> json) {
    return NguoiDung(
      id: json['id'],
      hoTen: json['fullName'],
      email: json['email'],
      matKhau: json['password'],
      soTaiKhoan: json['bankAccount'],
      nganHang: json['bankName'],
      avatar: json['avatar'],
    );
  }

  // toJson: Dùng cho API hoặc SharedPreferences
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'fullName': hoTen,
      'email': email,
      'password': matKhau,
      'bankAccount': soTaiKhoan,
      'bankName': nganHang,
      'avatar': avatar,
    };
  }

  // copyWith để cập nhật linh hoạt
  NguoiDung copyWith({
    int? id,
    String? hoTen,
    String? email,
    String? matKhau,
    String? soTaiKhoan,
    String? nganHang,
    String? avatar,
  }) {
    return NguoiDung(
      id: id ?? this.id,
      hoTen: hoTen ?? this.hoTen,
      email: email ?? this.email,
      matKhau: matKhau ?? this.matKhau,
      soTaiKhoan: soTaiKhoan ?? this.soTaiKhoan,
      nganHang: nganHang ?? this.nganHang,
      avatar: avatar ?? this.avatar,
    );
  }

  @override
  String toString() {
    return 'NguoiDung(id: $id, hoTen: $hoTen, email: $email, matKhau: $matKhau, soTaiKhoan: $soTaiKhoan, nganHang: $nganHang, avatar: $avatar)';
  }
}
