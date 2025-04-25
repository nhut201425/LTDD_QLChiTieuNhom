class ThanhVienNhom {
  int uID;
  int nID;
  String vaiTro;
  String ngayThamGia;

  ThanhVienNhom({
    required this.uID,
    required this.nID,
    required this.vaiTro,
    required this.ngayThamGia,
  });

  factory ThanhVienNhom.fromMap(Map<String, dynamic> map) {
    return ThanhVienNhom(
      uID: map['U_ID'],
      nID: map['N_ID'],
      vaiTro: map['VaiTro'],
      ngayThamGia: map['NgayThamGia'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'U_ID': uID,
      'N_ID': nID,
      'VaiTro': vaiTro,
      'NgayThamGia': ngayThamGia,
    };
  }

  @override
  String toString() {
    return 'ThanhVienNhom(uID: $uID, nID: $nID, vaiTro: $vaiTro, ngayThamGia: $ngayThamGia)';
  }
}
