import 'package:bis/database/repositories/customer_price_list_repository.dart';
import 'package:bis/shared/cache/cache_controller.dart';
import 'package:bis/database/repositories/price_list_repository.dart';
import 'package:bis/modules/payment_term_search/payment_term_search_arguments.dart';
import 'package:bis/modules/price_list_search/price_list_search_arguments.dart';
import 'package:bis/shared/models/company_unit.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/models/order_item.dart';
import 'package:bis/shared/models/order_type.dart';
import 'package:bis/shared/models/price_list.dart';
import 'package:bis/shared/settings.dart';
import 'package:flutter/material.dart';

class PriceListSearchController {
  final queryController = TextEditingController();

  late Customer _customer;

  List<PriceList> _priceLists = [];
  List<PriceList> get priceLists => _priceLists;

  PriceListSearchController(PriceListSearchArguments arguments) {
    _customer = arguments.customer!;
  }

  Future<void> query(int companyUnitId) async {
    await CacheController.instance.ensureOrderCatalog();
    final customerPriceLists = await CustomerPriceListRepository.instance.findByCustomerId(_customer.customerId!);
    final validPriceListCodes = customerPriceLists.isEmpty ? [Settings.instance.defaultPriceListCode] : customerPriceLists.map((e) => e.code).toList();

    final query = queryController.text;
    _priceLists = await PriceListRepository.instance.query(companyUnitId: companyUnitId, validCodes: validPriceListCodes, query: query);
  }

  void select(BuildContext context, PriceList select, {String? route, CompanyUnit? companyUnit, Customer? customer, OrderType? orderType, List<OrderItem>? items}) async {
    switch (route) {
      case '/payment_term_search':
        final arguments = PaymentTermSearchArguments(onSelectPushToRoute: '/order', companyUnit: companyUnit, customer: customer, priceList: select, orderType: orderType, items: items);
        await Navigator.pushNamed(context, route!, arguments: arguments);
        break;
      default:
        Navigator.pop(context, select);
        break;
    }
  }
}
