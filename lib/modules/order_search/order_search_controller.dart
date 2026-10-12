import 'package:bis/database/repositories/company_unit_repository.dart';
import 'package:bis/database/repositories/order_item_repository.dart';
import 'package:bis/database/repositories/order_repository.dart';
import 'package:bis/modules/company_unit_search/company_unit_search_arguments.dart';
import 'package:bis/modules/customer_search/customer_search_arguments.dart';
import 'package:bis/modules/order_register/order_arguments.dart';
import 'package:bis/shared/models/order.dart';
import 'package:bis/shared/models/order_item.dart';
import 'package:bis/shared/settings.dart';
import 'package:flutter/material.dart';

class OrderSearchController {
  final bool todayOnly;
  List<Order> orders = [];

  OrderSearchController({this.todayOnly = false});

  Future<void> init() async {
    await updateOrders();
  }

  Future<void> addOrder(BuildContext context) async {
    if (Settings.instance.isSingleCompany) {
      final companyUnit = await CompanyUnitRepository.instance.getSingle();
      await Navigator.pushNamed(context, '/search_customer',
          arguments: CustomerSearchArguments(
            //onSelectPushToRoute: '/price_list_search',
            onSelectPushToRoute: '/search_order_type',
            companyUnit: companyUnit,
            showAddButton: false,
          ));
    } else {
      await Navigator.pushNamed(context, '/search_company_unit',
          arguments: CompanyUnitSearchArguments(
            onSelectPushToRoute: '/search_customer',
          ));
    }
    await updateOrders();
  }

  Future<void> openOrder(BuildContext context, Order order) async {
    final items = await OrderItemRepository.instance.findByOrderId(order.id!);
    final total = totalTagPrice(items) - totalDiscount(items);

    await Navigator.pushNamed(context, '/order',
        arguments: OrderArguments(
          order: order,
          totalTagPrice: totalTagPrice(items),
          discountPercentage: order.discountPercentage,
          totalDiscount: totalDiscount(items),
          total: totalWithDiscount(total, order.discountPercentage),
          canEdit: order.draft || !order.synced,
        ));
  }

  Future<void> updateOrders() async {
    final all = await OrderRepository.instance.all();
    orders = todayOnly ? all.where((order) => order.isTodaySale).toList() : all;
  }

  double totalWithDiscount(double total, double discountPercentage) => discountPercentage > 0.0 ? total - ((total * discountPercentage) / 100) : total;

  double totalTagPrice(List<OrderItem> items) => items.fold(0.0, (previousValue, element) => previousValue + (element.tagPrice * element.quantity));

  double totalDiscount(List<OrderItem> items) => items.fold(0.0, (previousValue, element) => previousValue + (element.discountValue * element.quantity));
}
