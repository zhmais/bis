import 'dart:convert';

class ProductFamily {
  final int id;
  final int companyUnitId;
  final int productFamilyId;
  final String name;
  ProductFamily({
    required this.id,
    required this.companyUnitId,
    required this.productFamilyId,
    required this.name,
  });

  ProductFamily copyWith({
    int? id,
    int? companyUnitId,
    int? productFamilyId,
    String? name,
  }) {
    return ProductFamily(
      id: id ?? this.id,
      companyUnitId: companyUnitId ?? this.companyUnitId,
      productFamilyId: productFamilyId ?? this.productFamilyId,
      name: name ?? this.name,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'companyUnitId': companyUnitId,
      'productFamilyId': productFamilyId,
      'name': name,
    };
  }

  factory ProductFamily.fromMap(Map<String, dynamic> map) {
    return ProductFamily(
      id: map['id'],
      companyUnitId: map['companyUnitId'],
      productFamilyId: map['productFamilyId'],
      name: map['name'],
    );
  }

  String toJson() => json.encode(toMap());

  factory ProductFamily.fromJson(String source) =>
      ProductFamily.fromMap(json.decode(source));

  @override
  String toString() {
    return 'ProductFamily(id: $id, companyUnitId: $companyUnitId, productFamilyId: $productFamilyId, name: $name)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ProductFamily &&
        other.id == id &&
        other.companyUnitId == companyUnitId &&
        other.productFamilyId == productFamilyId &&
        other.name == name;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        companyUnitId.hashCode ^
        productFamilyId.hashCode ^
        name.hashCode;
  }
}
