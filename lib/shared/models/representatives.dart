import 'dart:convert';

class Representatives {
  final int? idRep;
  final String? name;

  Representatives({
    this.idRep,
    this.name,
  });

  Representatives copyWith({
    int? id,
    String? name,
  }) {
    return Representatives(
      idRep: id ?? this.idRep,
      name: name ?? this.name,
    );
  }

  factory Representatives.clearFrom(Representatives represensentatives) {
    return Representatives(idRep: represensentatives.idRep, name: represensentatives.name);
  }

  Map<String, dynamic> toMap() {
    return {
      'idRep': idRep,
      'name': name,
    };
  }

  factory Representatives.fromMap(Map<String, dynamic> map) {
    return Representatives(
      idRep: map['idRep'],
      name: map['name'],
    );
  }

  String toJson() => json.encode(toMap());

  factory Representatives.fromJson(String source) => Representatives.fromMap(json.decode(source));

  @override
  String toString() {
    return 'Representatives(idRep: $idRep, name: $name)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Representatives && other.idRep == idRep && other.name == name;
  }

  @override
  int get hashCode {
    return idRep.hashCode ^ name.hashCode;
  }
}
