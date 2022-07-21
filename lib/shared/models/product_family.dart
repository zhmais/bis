import 'dart:convert';

class ProductFamily {
  final int id;
  final int productFamilyId;
  final String name;
  ProductFamily({
    required this.id,
    required this.productFamilyId,
    required this.name,
  });

  ProductFamily copyWith({
    int? id,
    int? productFamilyId,
    String? name,
  }) {
    return ProductFamily(
      id: id ?? this.id,
      productFamilyId: productFamilyId ?? this.productFamilyId,
      name: name ?? this.name,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productFamilyId': productFamilyId,
      'name': name,
    };
  }

  factory ProductFamily.fromMap(Map<String, dynamic> map) {
    return ProductFamily(
      id: map['id'],
      productFamilyId: map['productFamilyId'],
      name: map['name'],
    );
  }

  String toJson() => json.encode(toMap());

  factory ProductFamily.fromJson(String source) => ProductFamily.fromMap(json.decode(source));

  @override
  String toString() {
    return 'ProductFamily(id: $id, productFamilyId: $productFamilyId, name: $name)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ProductFamily && other.id == id && other.productFamilyId == productFamilyId && other.name == name;
  }

  @override
  int get hashCode {
    return id.hashCode ^ productFamilyId.hashCode ^ name.hashCode;
  }
}
