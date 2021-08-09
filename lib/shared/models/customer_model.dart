import 'dart:convert';

class CustomerModel {
  final int? id;
  final String socialName;
  final String fantasyName;
  final String document;
  CustomerModel({
    this.id,
    required this.socialName,
    required this.fantasyName,
    required this.document,
  });

  CustomerModel copyWith({
    int? id,
    String? socialName,
    String? fantasyName,
    String? document,
  }) {
    return CustomerModel(
      id: id ?? this.id,
      socialName: socialName ?? this.socialName,
      fantasyName: fantasyName ?? this.fantasyName,
      document: document ?? this.document,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'socialName': socialName,
      'fantasyName': fantasyName,
      'document': document,
    };
  }

  factory CustomerModel.fromMap(Map<String, dynamic> map) {
    return CustomerModel(
      id: map['id'],
      socialName: map['socialName'],
      fantasyName: map['fantasyName'],
      document: map['document'],
    );
  }

  String toJson() => json.encode(toMap());

  factory CustomerModel.fromJson(String source) =>
      CustomerModel.fromMap(json.decode(source));

  @override
  String toString() {
    return 'CustomerModel(id: $id, socialName: $socialName, fantasyName: $fantasyName, document: $document)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is CustomerModel &&
        other.id == id &&
        other.socialName == socialName &&
        other.fantasyName == fantasyName &&
        other.document == document;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        socialName.hashCode ^
        fantasyName.hashCode ^
        document.hashCode;
  }
}
