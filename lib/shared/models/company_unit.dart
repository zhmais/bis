import 'dart:convert';

class CompanyUnit {
  final int id;
  final String socialName;
  final String fantasyName;
  final String document;
  final String? uf;
  final String? city;
  CompanyUnit({
    required this.id,
    required this.socialName,
    required this.fantasyName,
    required this.document,
    this.uf,
    this.city,
  });

  CompanyUnit copyWith({
    int? id,
    String? socialName,
    String? fantasyName,
    String? document,
    String? uf,
    String? city,
  }) {
    return CompanyUnit(
      id: id ?? this.id,
      socialName: socialName ?? this.socialName,
      fantasyName: fantasyName ?? this.fantasyName,
      document: document ?? this.document,
      uf: uf ?? this.uf,
      city: city ?? this.city,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'socialName': socialName,
      'fantasyName': fantasyName,
      'document': document,
      'uf': uf,
      'city': city,
    };
  }

  factory CompanyUnit.fromMap(Map<String, dynamic> map) {
    return CompanyUnit(
      id: map['id'],
      socialName: map['socialName'],
      fantasyName: map['fantasyName'],
      document: map['document'],
      uf: map['uf'],
      city: map['city'],
    );
  }

  String toJson() => json.encode(toMap());

  factory CompanyUnit.fromJson(String source) =>
      CompanyUnit.fromMap(json.decode(source));

  @override
  String toString() {
    return 'CompanyUnit(id: $id, socialName: $socialName, fantasyName: $fantasyName, document: $document, uf: $uf, city: $city)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is CompanyUnit &&
        other.id == id &&
        other.socialName == socialName &&
        other.fantasyName == fantasyName &&
        other.document == document &&
        other.uf == uf &&
        other.city == city;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        socialName.hashCode ^
        fantasyName.hashCode ^
        document.hashCode ^
        uf.hashCode ^
        city.hashCode;
  }
}
