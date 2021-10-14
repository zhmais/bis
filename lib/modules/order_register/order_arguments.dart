import 'package:bis/shared/models/order.dart';

class OrderArguments {
  final Order order;
  final double? discountPercentage;
  final double? total;
  final double? totalTagPrice;
  final double? totalDiscount;
  final bool? canEdit;

  OrderArguments({
    required this.order,
    this.discountPercentage,
    this.total,
    this.totalTagPrice,
    this.totalDiscount,
    this.canEdit,
  });
}
