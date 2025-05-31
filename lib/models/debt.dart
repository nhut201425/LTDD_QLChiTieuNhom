class Debt {
  final int idChiTieu;
  final int userId;
  final double soTienPhaiTra;
  final String moTaChiTieu;
  final String ngayChi;
  final String trangThai;

  Debt({
    required this.idChiTieu,
    required this.userId,
    required this.soTienPhaiTra,
    required this.moTaChiTieu,
    required this.ngayChi,
    required this.trangThai,
  });

  factory Debt.fromMap(Map<String, dynamic> map) {
    return Debt(
      idChiTieu: map['ID_ChiTieu'] as int,
      userId: map['U_ID'] as int,
      soTienPhaiTra: (map['SoTienPhaiTra'] as num).toDouble(),
      moTaChiTieu: map['MoTa'] as String,
      ngayChi: map['NgayChi'] as String,
      trangThai: map['TrangThai'] as String,
    );
  }


  @override
  String toString() {
    return 'Debt(ID_ChiTieu: $idChiTieu, User: $userId, SoTien: $soTienPhaiTra, MoTa: $moTaChiTieu, NgayChi: $ngayChi, TrangThai: $trangThai)';
  }
}
