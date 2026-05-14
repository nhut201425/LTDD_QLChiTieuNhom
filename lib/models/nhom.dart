class Groups {
  final int? id;
  final String name;
  String? avatarPath;
  String? backgroundPath;

  Groups({this.id, required this.name, this.avatarPath, this.backgroundPath});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'avatarPath': avatarPath,
      'backgroundPath': backgroundPath,
    };
  }

  factory Groups.fromMap(Map<String, dynamic> map) {
    return Groups(
      id: map['id'],
      name: map['name'],
      avatarPath: map['avatarPath'],
      backgroundPath: map['backgroundPath'],
    );
  }

  
}
