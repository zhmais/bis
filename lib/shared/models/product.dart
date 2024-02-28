import 'dart:convert';

class Product {
  final int companyUnitId;
  final String productId;
  final String barCode;
  final int priceListId;
  final String name;
  final String brandName;
  final String familyName;
  final double stock;
  final double tagPrice;
  final double percDesc;
  final double discountValue;
  final double discountPercentage;
  final double? maximumDiscountPercentage;
  final double? minimumPrice;
  final String? urlImage1;
  final String? grupoDescProd;

  Product({
    required this.companyUnitId,
    required this.productId,
    required this.barCode,
    required this.priceListId,
    required this.name,
    required this.brandName,
    required this.familyName,
    required this.stock,
    required this.tagPrice,
    required this.percDesc,
    required this.discountValue,
    required this.discountPercentage,
    required this.maximumDiscountPercentage,
    required this.minimumPrice,
    this.urlImage1,
    required this.grupoDescProd,
  });

  Product copyWith({
    int? companyUnitId,
    String? productId,
    String? barCode,
    int? priceListId,
    String? name,
    String? brandName,
    String? familyName,
    double? stock,
    double? tagPrice,
    double? percDesc,
    double? discountValue,
    double? discountPercentage,
    double? maximumDiscountPercentage,
    double? minimumPrice,
    String? urlImage1,
    String? grupoDescProd,
  }) {
    return Product(
      companyUnitId: companyUnitId ?? this.companyUnitId,
      productId: productId ?? this.productId,
      barCode: barCode ?? this.barCode,
      priceListId: priceListId ?? this.priceListId,
      name: name ?? this.name,
      brandName: brandName ?? this.brandName,
      familyName: familyName ?? this.familyName,
      stock: stock ?? this.stock,
      tagPrice: tagPrice ?? this.tagPrice,
      percDesc: percDesc ?? this.percDesc,
      discountValue: discountValue ?? this.discountValue,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      maximumDiscountPercentage: maximumDiscountPercentage ?? this.maximumDiscountPercentage,
      minimumPrice: minimumPrice ?? this.minimumPrice,
      urlImage1: urlImage1 ?? this.urlImage1,
      grupoDescProd: grupoDescProd ?? this.grupoDescProd,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'companyUnitId': companyUnitId,
      'productId': productId,
      'barCode': barCode,
      'priceListId': priceListId,
      'name': name,
      'brandName': brandName,
      'familyName': familyName,
      'stock': stock,
      'tagPrice': tagPrice,
      'percDesc': percDesc,
      'discountValue': discountValue,
      'discountPercentage': discountPercentage,
      'maximumDiscountPercentage': maximumDiscountPercentage,
      'minimumPrice': minimumPrice,
      'urlImage1': urlImage1,
      'grupoDescProd': grupoDescProd,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      companyUnitId: map['companyUnitId'],
      productId: map['productId'],
      barCode: map['barCode'] ?? '',
      priceListId: map['priceListId'],
      name: map['name'],
      brandName: map['brandName'],
      familyName: map['familyName'],
      percDesc: map['percDesc'] ?? 0,
      stock: map['stock'],
      tagPrice: map['tagPrice'],
      discountValue: map['discountValue'],
      discountPercentage: map['discountPercentage'],
      maximumDiscountPercentage: map['maximumDiscountPercentage'],
      minimumPrice: map['minimumPrice'],
      urlImage1: map['urlImage1'],
      grupoDescProd: map['grupoDescProd'],
    );
  }

  String toJson() => json.encode(toMap());

  factory Product.fromJson(String source) => Product.fromMap(json.decode(source));

  @override
  String toString() {
    return 'Product(companyUnitId: $companyUnitId, productId: $productId, barCode: $barCode, priceListId: $priceListId, name: $name, brandName: $brandName, familyName: $familyName, stock: $stock, tagPrice: $tagPrice, percDesc: $percDesc, discountValue: $discountValue, discountPercentage: $discountPercentage, maximumDiscountPercentage: $maximumDiscountPercentage, minimumPrice: $minimumPrice, urlImage1: $urlImage1, grupoDescProd: $grupoDescProd)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Product && other.companyUnitId == companyUnitId && other.productId == productId && other.barCode == barCode && other.priceListId == priceListId && other.name == name && other.brandName == brandName && other.familyName == familyName && other.stock == stock && other.tagPrice == tagPrice && other.percDesc == percDesc && other.discountValue == discountValue && other.discountPercentage == discountPercentage && other.maximumDiscountPercentage == maximumDiscountPercentage && other.minimumPrice == minimumPrice && other.urlImage1 == urlImage1 && other.grupoDescProd == grupoDescProd;
  }

  @override
  int get hashCode {
    return companyUnitId.hashCode ^ productId.hashCode ^ barCode.hashCode ^ priceListId.hashCode ^ name.hashCode ^ brandName.hashCode ^ familyName.hashCode ^ stock.hashCode ^ tagPrice.hashCode ^ percDesc.hashCode ^ discountValue.hashCode ^ discountPercentage.hashCode ^ maximumDiscountPercentage.hashCode ^ minimumPrice.hashCode ^ urlImage1.hashCode ^ grupoDescProd.hashCode;
  }
}
