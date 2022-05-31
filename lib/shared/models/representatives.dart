import 'dart:convert';

class Representatives {
  final int? id;
  final String? name;

  Representatives({
    this.id,
    this.name,
  });

  Representatives copyWith({
    int? id,
    String? name,
  }) {
    return Representatives(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }

  factory Representatives.clearFrom(Representatives represensentatives) {
    return Representatives(id: represensentatives.id, name: represensentatives.name);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
    };
  }

  factory Representatives.fromMap(Map<String, dynamic> map) {
    return Representatives(
      id: map['id'],
      name: map['name'],
    );
  }

  String toJson() => json.encode(toMap());

  factory Representatives.fromJson(String source) => Representatives.fromMap(json.decode(source));

  @override
  String toString() {
    return 'Representatives(id: $id, name: $name)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Representatives && other.id == id && other.name == name;
  }

  @override
  int get hashCode {
    return id.hashCode ^ name.hashCode;
  }
}
