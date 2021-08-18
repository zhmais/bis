import 'dart:convert';

class ProductBrand {
  final int id;
  final int companyUnitId;
  final int productBrandId;
  final String name;
  ProductBrand({
    required this.id,
    required this.companyUnitId,
    required this.productBrandId,
    required this.name,
  });

  ProductBrand copyWith({
    int? id,
    int? companyUnitId,
    int? productBrandId,
    String? name,
  }) {
    return ProductBrand(
      id: id ?? this.id,
      companyUnitId: companyUnitId ?? this.companyUnitId,
      productBrandId: productBrandId ?? this.productBrandId,
      name: name ?? this.name,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'companyUnitId': companyUnitId,
      'productBrandId': productBrandId,
      'name': name,
    };
  }

  factory ProductBrand.fromMap(Map<String, dynamic> map) {
    return ProductBrand(
      id: map['id'],
      companyUnitId: map['companyUnitId'],
      productBrandId: map['productBrandId'],
      name: map['name'],
    );
  }

  String toJson() => json.encode(toMap());

  factory ProductBrand.fromJson(String source) =>
      ProductBrand.fromMap(json.decode(source));

  @override
  String toString() {
    return 'ProductBrand(id: $id, companyUnitId: $companyUnitId, productBrandId: $productBrandId, name: $name)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ProductBrand &&
        other.id == id &&
        other.companyUnitId == companyUnitId &&
        other.productBrandId == productBrandId &&
        other.name == name;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        companyUnitId.hashCode ^
        productBrandId.hashCode ^
        name.hashCode;
  }
}
