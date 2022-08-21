import 'dart:convert';

class ProductBrand {
  final int productBrandId;
  final String name;
  ProductBrand({
    required this.productBrandId,
    required this.name,
  });

  ProductBrand copyWith({
    int? id,
    int? productBrandId,
    String? name,
  }) {
    return ProductBrand(
      productBrandId: productBrandId ?? this.productBrandId,
      name: name ?? this.name,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productBrandId': productBrandId,
      'name': name,
    };
  }

  factory ProductBrand.fromMap(Map<String, dynamic> map) {
    return ProductBrand(
      productBrandId: map['productBrandId'],
      name: map['name'],
    );
  }

  String toJson() => json.encode(toMap());

  factory ProductBrand.fromJson(String source) => ProductBrand.fromMap(json.decode(source));

  @override
  String toString() {
    return 'ProductBrand(productBrandId: $productBrandId, name: $name)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ProductBrand && other.productBrandId == productBrandId && other.name == name;
  }

  @override
  int get hashCode {
    return productBrandId.hashCode ^ name.hashCode;
  }
}
