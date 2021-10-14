import 'package:bis/database/repositories/price_list_repository.dart';
import 'package:bis/modules/payment_term_search/payment_term_search_arguments.dart';
import 'package:bis/shared/models/company_unit.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/models/price_list.dart';
import 'package:flutter/material.dart';

class PriceListSearchController {
  final queryController = TextEditingController();

  List<PriceList> _priceLists = [];
  List<PriceList> get priceLists => _priceLists;

  Future<void> query(int companyUnitId) async {
    final query = queryController.text;
    _priceLists = await PriceListRepository.instance.query(
      companyUnitId: companyUnitId,
      priceListId: int.tryParse(query),
      name: query,
    );
  }

  void select(
    BuildContext context,
    PriceList select, {
    String? route,
    CompanyUnit? companyUnit,
    Customer? customer,
  }) async {
    switch (route) {
      case '/payment_term_search':
        final arguments = PaymentTermSearchArguments(
          onSelectPushToRoute: '/order',
          companyUnit: companyUnit,
          customer: customer,
          priceList: select,
        );
        await Navigator.pushNamed(context, route!, arguments: arguments);
        break;
      default:
        Navigator.pop(context, select);
        break;
    }
  }
}
