import 'dart:convert';

class ProductStock {
  final int companyUnitId;
  final String depositId;
  final String productId;
  final String productBatch;
  final String batchDate;
  final double stock;

  ProductStock({
    required this.companyUnitId,
    required this.depositId,
    required this.productId,
    required this.productBatch,
    required this.batchDate,
    required this.stock,
  });

  ProductStock copyWith({
    int? companyUnitId,
    String? depositId,
    String? productId,
    String? productBatch,
    String? batchDate,
    double? stock,
  }) {
    return ProductStock(
      companyUnitId: companyUnitId ?? this.companyUnitId,
      depositId: depositId ?? this.depositId,
      productId: productId ?? this.productId,
      productBatch: productBatch ?? this.productBatch,
      batchDate: batchDate ?? this.batchDate,
      stock: stock ?? this.stock,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'companyUnitId': companyUnitId,
      'depositId': depositId,
      'productId': productId,
      'productBatch': productBatch,
      'batchDate': batchDate,
      'stock': stock,
    };
  }

  factory ProductStock.fromMap(Map<String, dynamic> map) {
    return ProductStock(
      companyUnitId: map['companyUnitId'],
      depositId: map['depositId'],
      productId: map['productId'],
      productBatch: map['productBatch'],
      batchDate: map['batchDate'],
      stock: map['stock'],
    );
  }

  String toJson() => json.encode(toMap());

  factory ProductStock.fromJson(String source) => ProductStock.fromMap(json.decode(source));

  @override
  String toString() {
    return 'ProductStock(companyUnitId: $companyUnitId, depositId: $depositId, productId: $productId, productBatch: $productBatch, batchDate: $batchDate, stock: $stock)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ProductStock && other.companyUnitId == companyUnitId && other.depositId == depositId && other.productId == productId && other.productBatch == productBatch && other.batchDate == batchDate && other.stock == stock;
  }

  @override
  int get hashCode {
    return companyUnitId.hashCode ^ depositId.hashCode ^ productId.hashCode ^ productBatch.hashCode ^ batchDate.hashCode ^ stock.hashCode;
  }
}
