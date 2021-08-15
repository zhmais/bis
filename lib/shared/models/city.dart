import 'dart:convert';

class City {
  final int id;
  final String name;
  final String uf;
  City({
    required this.id,
    required this.name,
    required this.uf,
  });

  City copyWith({
    int? id,
    String? name,
    String? uf,
  }) {
    return City(
      id: id ?? this.id,
      name: name ?? this.name,
      uf: uf ?? this.uf,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'uf': uf,
    };
  }

  factory City.fromMap(Map<String, dynamic> map) {
    return City(
      id: map['id'],
      name: map['name'],
      uf: map['uf'],
    );
  }

  String toJson() => json.encode(toMap());

  factory City.fromJson(String source) => City.fromMap(json.decode(source));

  @override
  String toString() => 'City(id: $id, name: $name, uf: $uf)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is City &&
        other.id == id &&
        other.name == name &&
        other.uf == uf;
  }

  @override
  int get hashCode => id.hashCode ^ name.hashCode ^ uf.hashCode;
}
