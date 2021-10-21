import 'dart:convert';

class PriceList {
  final int id;
  final int companyUnitId;
  final int priceListId;
  final int representativeId;
  final String name;
  final int? code;
  PriceList({
    required this.id,
    required this.companyUnitId,
    required this.priceListId,
    required this.representativeId,
    required this.name,
    this.code,
  });

  PriceList copyWith({
    int? id,
    int? companyUnitId,
    int? priceListId,
    int? representativeId,
    String? name,
    int? code,
  }) {
    return PriceList(
      id: id ?? this.id,
      companyUnitId: companyUnitId ?? this.companyUnitId,
      priceListId: priceListId ?? this.priceListId,
      representativeId: representativeId ?? this.representativeId,
      name: name ?? this.name,
      code: code ?? this.code,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'companyUnitId': companyUnitId,
      'priceListId': priceListId,
      'representativeId': representativeId,
      'name': name,
      'code': code,
    };
  }

  factory PriceList.fromMap(Map<String, dynamic> map) {
    return PriceList(
      id: map['id'],
      companyUnitId: map['companyUnitId'],
      priceListId: map['priceListId'],
      representativeId: map['representativeId'],
      name: map['name'],
      code: map['code'],
    );
  }

  String toJson() => json.encode(toMap());

  factory PriceList.fromJson(String source) =>
      PriceList.fromMap(json.decode(source));

  @override
  String toString() {
    return 'PriceList(id: $id, companyUnitId: $companyUnitId, priceListId: $priceListId, representativeId: $representativeId, name: $name, code: $code)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is PriceList &&
        other.id == id &&
        other.companyUnitId == companyUnitId &&
        other.priceListId == priceListId &&
        other.representativeId == representativeId &&
        other.name == name &&
        other.code == code;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        companyUnitId.hashCode ^
        priceListId.hashCode ^
        representativeId.hashCode ^
        name.hashCode ^
        code.hashCode;
  }
}
