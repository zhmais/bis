import 'dart:convert';

class PriceList {
  final int id;
  final int companyUnitId;
  final int priceListId;
  final int representativeId;
  final String name;
  PriceList({
    required this.id,
    required this.companyUnitId,
    required this.priceListId,
    required this.representativeId,
    required this.name,
  });

  PriceList copyWith({
    int? id,
    int? companyUnitId,
    int? priceListId,
    int? representativeId,
    String? name,
  }) {
    return PriceList(
      id: id ?? this.id,
      companyUnitId: companyUnitId ?? this.companyUnitId,
      priceListId: priceListId ?? this.priceListId,
      representativeId: representativeId ?? this.representativeId,
      name: name ?? this.name,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'companyUnitId': companyUnitId,
      'priceListId': priceListId,
      'representativeId': representativeId,
      'name': name,
    };
  }

  factory PriceList.fromMap(Map<String, dynamic> map) {
    return PriceList(
      id: map['id'],
      companyUnitId: map['companyUnitId'],
      priceListId: map['priceListId'],
      representativeId: map['representativeId'],
      name: map['name'],
    );
  }

  String toJson() => json.encode(toMap());

  factory PriceList.fromJson(String source) =>
      PriceList.fromMap(json.decode(source));

  @override
  String toString() {
    return 'PriceList(id: $id, companyUnitId: $companyUnitId, priceListId: $priceListId, representativeId: $representativeId, name: $name)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is PriceList &&
        other.id == id &&
        other.companyUnitId == companyUnitId &&
        other.priceListId == priceListId &&
        other.representativeId == representativeId &&
        other.name == name;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        companyUnitId.hashCode ^
        priceListId.hashCode ^
        representativeId.hashCode ^
        name.hashCode;
  }
}
