class ChiTietNhom {
  int uID;
  int nID;
  String vaiTro;
  DateTime ngayThamGia;

  ChiTietNhom({
    required this.uID,
    required this.nID,
    required this.vaiTro,
    required this.ngayThamGia,
  });

  factory ChiTietNhom.fromMap(Map<String, dynamic> map) {
    return ChiTietNhom(
      uID: map['U_ID'],
      nID: map['N_ID'],
      vaiTro: map['VaiTro'],
      ngayThamGia: DateTime.parse(map['NgayThamGia']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'U_ID': uID,
      'N_ID': nID,
      'VaiTro': vaiTro,
      'NgayThamGia': ngayThamGia.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'ThanhVienNhom(uID: $uID, nID: $nID, vaiTro: $vaiTro, ngayThamGia: $ngayThamGia)';
  }
}
