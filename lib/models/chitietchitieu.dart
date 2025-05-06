class ChiTietChiTieu {
  int idChiTieu;
  int uId;
  double heSoThanhToan;
  double soTienPhaiTra;
  String trangThai;

  ChiTietChiTieu({
    required this.idChiTieu,
    required this.uId,
    required this.heSoThanhToan,
    required this.soTienPhaiTra,
    required this.trangThai,
  });

  factory ChiTietChiTieu.fromMap(Map<String, dynamic> map) {
    return ChiTietChiTieu(
      idChiTieu: map['ID_ChiTieu'],
      uId: map['U_ID'],
      heSoThanhToan: map['HeSoThanhToan'],
      soTienPhaiTra: map['SoTienPhaiTra'],
      trangThai: map['TrangThai'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ID_ChiTieu': idChiTieu,
      'U_ID': uId,
      'HeSoThanhToan': heSoThanhToan,
      'SoTienPhaiTra': soTienPhaiTra,
      'TrangThai': trangThai,
    };
  }

  @override
  String toString() {
    return 'ChiTietChiTieu(ID_ChiTieu: $idChiTieu, U_ID: $uId, HeSo: $heSoThanhToan, SoTienPhaiTra: $soTienPhaiTra, TrangThai: $trangThai)';
  }
}
