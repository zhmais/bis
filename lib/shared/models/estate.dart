import 'dart:convert';

class Estate {
  final int? id;
  final String uf;
  final String name;
  Estate({
    this.id,
    required this.uf,
    required this.name,
  });

  Estate copyWith({
    int? id,
    String? uf,
    String? name,
  }) {
    return Estate(
      id: id ?? this.id,
      uf: uf ?? this.uf,
      name: name ?? this.name,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'uf': uf,
      'name': name,
    };
  }

  factory Estate.fromMap(Map<String, dynamic> map) {
    return Estate(
      id: map['id'],
      uf: map['uf'],
      name: map['name'],
    );
  }

  String toJson() => json.encode(toMap());

  factory Estate.fromJson(String source) => Estate.fromMap(json.decode(source));

  @override
  String toString() => 'State(id: $id, uf: $uf, name: $name)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Estate &&
        other.id == id &&
        other.uf == uf &&
        other.name == name;
  }

  @override
  int get hashCode => id.hashCode ^ uf.hashCode ^ name.hashCode;
}
