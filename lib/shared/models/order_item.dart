import 'dart:convert';

class OrderItem {
  final int? id;
  final int orderId;
  final String productId;
  final String barCode;
  final String productName;
  final String brandName;
  final String familyName;
  final double quantity;
  final double tagPrice;
  final double discountValue;
  final double salePrice;
  OrderItem({
    this.id,
    required this.orderId,
    required this.productId,
    required this.barCode,
    required this.productName,
    required this.brandName,
    required this.familyName,
    required this.quantity,
    required this.tagPrice,
    required this.discountValue,
    required this.salePrice,
  });

  OrderItem copyWith({
    int? id,
    int? orderId,
    String? productId,
    String? barCode,
    String? productName,
    String? brandName,
    String? familyName,
    double? quantity,
    double? tagPrice,
    double? discountValue,
    double? salePrice,
  }) {
    return OrderItem(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      productId: productId ?? this.productId,
      barCode: barCode ?? this.barCode,
      productName: productName ?? this.productName,
      brandName: brandName ?? this.brandName,
      familyName: familyName ?? this.familyName,
      quantity: quantity ?? this.quantity,
      tagPrice: tagPrice ?? this.tagPrice,
      discountValue: discountValue ?? this.discountValue,
      salePrice: salePrice ?? this.salePrice,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'orderId': orderId,
      'productId': productId,
      'barCode': barCode,
      'productName': productName,
      'brandName': brandName,
      'familyName': familyName,
      'quantity': quantity,
      'tagPrice': tagPrice,
      'discountValue': discountValue,
      'salePrice': salePrice,
    };
  }

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      id: map['id'],
      orderId: map['orderId'],
      productId: map['productId'],
      barCode: map['barCode'],
      productName: map['productName'],
      brandName: map['brandName'],
      familyName: map['familyName'],
      quantity: map['quantity'],
      tagPrice: map['tagPrice'],
      discountValue: map['discountValue'],
      salePrice: map['salePrice'],
    );
  }

  String toJson() => json.encode(toMap());

  factory OrderItem.fromJson(String source) => OrderItem.fromMap(json.decode(source));

  @override
  String toString() {
    return 'OrderItem(id: $id, orderId: $orderId, productId: $productId, barCode: $barCode, productName: $productName, brandName: $brandName, familyName: $familyName, quantity: $quantity, tagPrice: $tagPrice, discountValue: $discountValue, salePrice: $salePrice)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is OrderItem && other.id == id && other.orderId == orderId && other.productId == productId && other.barCode == barCode && other.productName == productName && other.brandName == brandName && other.familyName == familyName && other.quantity == quantity && other.tagPrice == tagPrice && other.discountValue == discountValue && other.salePrice == salePrice;
  }

  @override
  int get hashCode {
    return id.hashCode ^ orderId.hashCode ^ productId.hashCode ^ barCode.hashCode ^ productName.hashCode ^ brandName.hashCode ^ familyName.hashCode ^ quantity.hashCode ^ tagPrice.hashCode ^ discountValue.hashCode ^ salePrice.hashCode;
  }
}
