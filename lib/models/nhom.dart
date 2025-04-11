class Groups {
  final int? id;
  final String name;

  Groups({
    this.id,
    required this.name,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
    };
  }

  factory Groups.fromMap(Map<String, dynamic> map) {
    return Groups(
      id: map['id'],
      name: map['name'],
    );
  }
}
