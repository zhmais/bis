import 'dart:convert';

class State {
  final int id;
  final int uf;
  final int name;
  State({
    required this.id,
    required this.uf,
    required this.name,
  });

  State copyWith({
    int? id,
    int? uf,
    int? name,
  }) {
    return State(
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

  factory State.fromMap(Map<String, dynamic> map) {
    return State(
      id: map['id'],
      uf: map['uf'],
      name: map['name'],
    );
  }

  String toJson() => json.encode(toMap());

  factory State.fromJson(String source) => State.fromMap(json.decode(source));

  @override
  String toString() => 'State(id: $id, uf: $uf, name: $name)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is State &&
        other.id == id &&
        other.uf == uf &&
        other.name == name;
  }

  @override
  int get hashCode => id.hashCode ^ uf.hashCode ^ name.hashCode;
}
