import 'package:bis/modules/price_list_search/price_list_search_arguments.dart';
import 'package:bis/shared/models/company_unit.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/models/order_item.dart';
import 'package:bis/shared/models/order_type.dart';
import 'package:bis/shared/models/price_list.dart';
import 'package:flutter/material.dart';

class OrderTypeSearchController {
  final queryController = TextEditingController();

  List<PriceList> _priceLists = [];
  List<PriceList> get priceLists => _priceLists;

  //OrderTypeSearchController(OrderTypeSearchArguments arguments) {}

  void select(BuildContext context, OrderType select, {String? route, CompanyUnit? companyUnit, Customer? customer, List<OrderItem>? items}) async {
    switch (route) {
      case '/price_list_search':
        final arguments = PriceListSearchArguments(onSelectPushToRoute: '/payment_term_search', companyUnit: companyUnit, customer: customer, orderType: select, items: items);
        await Navigator.pushNamed(context, route!, arguments: arguments);
        break;
      default:
        Navigator.pop(context, select);
        break;
    }
  }
}
