class ChiTieu {
  int? id;
  int nhomID;
  double soTien;
  String moTa;
  String ngayChi;
  int? nguoiThanhToan;

  ChiTieu({
    this.id,
    required this.nhomID,
    required this.soTien,
    required this.moTa,
    required this.ngayChi,
    this.nguoiThanhToan,
  });

  factory ChiTieu.fromMap(Map<String, dynamic> map) {
    return ChiTieu(
      id: map['ID_ChiTieu'],
      nhomID: map['ID_Nhom'],
      soTien: map['SoTien'],
      moTa: map['MoTa'],
      ngayChi: map['NgayChi'],
      nguoiThanhToan: map['NguoiThanhToan'],
    );
  }

  Map<String, dynamic> toMap() {
    final map = {
      'ID_Nhom': nhomID,
      'SoTien': soTien,
      'MoTa': moTa,
      'NgayChi': ngayChi,
      'NguoiThanhToan': nguoiThanhToan,
    };
    if (id != null) map['ID_ChiTieu'] = id;
    return map;
  }

  @override
  String toString() {
    return 'ChiTieu(id: $id, nhomID: $nhomID, soTien: $soTien, moTa: $moTa, ngayChi: $ngayChi, nguoiThanhToan: $nguoiThanhToan)';
  }
}
