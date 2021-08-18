import 'dart:convert';

class Product {
  final int id;
  final int companyUnitId;
  final int productId;
  final int priceListId;
  final String productName;
  final String brandName;
  final String familyName;
  final double stock;
  final double tagPrice;
  final double discountValue;
  final double discountPercentage;
  Product({
    required this.id,
    required this.companyUnitId,
    required this.productId,
    required this.priceListId,
    required this.productName,
    required this.brandName,
    required this.familyName,
    required this.stock,
    required this.tagPrice,
    required this.discountValue,
    required this.discountPercentage,
  });

  Product copyWith({
    int? id,
    int? companyUnitId,
    int? productId,
    int? priceListId,
    String? productName,
    String? brandName,
    String? familyName,
    double? stock,
    double? tagPrice,
    double? discountValue,
    double? discountPercentage,
  }) {
    return Product(
      id: id ?? this.id,
      companyUnitId: companyUnitId ?? this.companyUnitId,
      productId: productId ?? this.productId,
      priceListId: priceListId ?? this.priceListId,
      productName: productName ?? this.productName,
      brandName: brandName ?? this.brandName,
      familyName: familyName ?? this.familyName,
      stock: stock ?? this.stock,
      tagPrice: tagPrice ?? this.tagPrice,
      discountValue: discountValue ?? this.discountValue,
      discountPercentage: discountPercentage ?? this.discountPercentage,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'companyUnitId': companyUnitId,
      'productId': productId,
      'priceListId': priceListId,
      'productName': productName,
      'brandName': brandName,
      'familyName': familyName,
      'stock': stock,
      'tagPrice': tagPrice,
      'discountValue': discountValue,
      'discountPercentage': discountPercentage,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      companyUnitId: map['companyUnitId'],
      productId: map['productId'],
      priceListId: map['priceListId'],
      productName: map['productName'],
      brandName: map['brandName'],
      familyName: map['familyName'],
      stock: map['stock'],
      tagPrice: map['tagPrice'],
      discountValue: map['discountValue'],
      discountPercentage: map['discountPercentage'],
    );
  }

  String toJson() => json.encode(toMap());

  factory Product.fromJson(String source) =>
      Product.fromMap(json.decode(source));

  @override
  String toString() {
    return 'Product(id: $id, companyUnitId: $companyUnitId, productId: $productId, priceListId: $priceListId, productName: $productName, brandName: $brandName, familyName: $familyName, stock: $stock, tagPrice: $tagPrice, discountValue: $discountValue, discountPercentage: $discountPercentage)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Product &&
        other.id == id &&
        other.companyUnitId == companyUnitId &&
        other.productId == productId &&
        other.priceListId == priceListId &&
        other.productName == productName &&
        other.brandName == brandName &&
        other.familyName == familyName &&
        other.stock == stock &&
        other.tagPrice == tagPrice &&
        other.discountValue == discountValue &&
        other.discountPercentage == discountPercentage;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        companyUnitId.hashCode ^
        productId.hashCode ^
        priceListId.hashCode ^
        productName.hashCode ^
        brandName.hashCode ^
        familyName.hashCode ^
        stock.hashCode ^
        tagPrice.hashCode ^
        discountValue.hashCode ^
        discountPercentage.hashCode;
  }
}
