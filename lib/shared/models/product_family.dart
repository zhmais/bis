import 'dart:convert';

class ProductFamily {
  final int productFamilyId;
  final String name;
  ProductFamily({
    required this.productFamilyId,
    required this.name,
  });

  ProductFamily copyWith({
    int? productFamilyId,
    String? name,
  }) {
    return ProductFamily(
      productFamilyId: productFamilyId ?? this.productFamilyId,
      name: name ?? this.name,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productFamilyId': productFamilyId,
      'name': name,
    };
  }

  factory ProductFamily.fromMap(Map<String, dynamic> map) {
    return ProductFamily(
      productFamilyId: map['productFamilyId'],
      name: map['name'],
    );
  }

  String toJson() => json.encode(toMap());

  factory ProductFamily.fromJson(String source) => ProductFamily.fromMap(json.decode(source));

  @override
  String toString() {
    return 'ProductFamily(productFamilyId: $productFamilyId, name: $name)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ProductFamily && other.productFamilyId == productFamilyId && other.name == name;
  }

  @override
  int get hashCode {
    return productFamilyId.hashCode ^ name.hashCode;
  }
}
