import 'package:bis/database/repositories/order_item_repository.dart';
import 'package:bis/database/repositories/order_repository.dart';
import 'package:bis/shared/models/order.dart';
import 'package:bis/shared/models/order_item.dart';
import 'package:flutter/material.dart';

class OrdersController {
  List<Order> orders = [];

  Future<void> init() async {
    await updateOrders();
  }

  Future<void> addOrder(BuildContext context) async {
    await Navigator.pushNamed(context, '/unit_search');
    await updateOrders();
  }

  Future<void> openOrder(BuildContext context, Order order) async {
    final items = await OrderItemRepository.instance.findByOrderId(order.id!);
    final total = totalTagPrice(items) - totalDiscount(items);

    await Navigator.pushNamed(context, '/order', arguments: {
      'orderId': order.id,
      'total': totalWithDiscount(total, order.discountPercentage),
      'totalTagPrice': totalTagPrice(items),
      'totalDiscount': totalDiscount(items),
      'discountPercentage': order.discountPercentage,
      'canEdit': order.draft || !order.synced
    });
  }

  Future<void> updateOrders() async =>
      orders = await OrderRepository.instance.all();

  double totalWithDiscount(double total, double discountPercentage) =>
      discountPercentage > 0.0
          ? total - ((total * discountPercentage) / 100)
          : total;

  double totalTagPrice(List<OrderItem> items) => items.fold(
      0.0,
      (previousValue, element) =>
          previousValue + (element.tagPrice * element.quantity));

  double totalDiscount(List<OrderItem> items) => items.fold(
      0.0,
      (previousValue, element) =>
          previousValue + (element.discountValue * element.quantity));
}
