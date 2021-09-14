import 'package:bis/database/repositories/order_repository.dart';
import 'package:bis/shared/models/order.dart';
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
    await Navigator.pushNamed(context, '/order', arguments: {
      'orderId': order.id,
      'total': order.total,
      'discountPercentage': order.discountPercentage,
      'canEdit': order.draft || !order.synced
    });
  }

  Future<void> updateOrders() async =>
      orders = await OrderRepository.instance.all();
}
