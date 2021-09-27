import 'package:bis/database/repositories/price_list_repository.dart';
import 'package:bis/shared/models/price_list.dart';
import 'package:flutter/material.dart';

class PriceListSearchController {
  final queryController = TextEditingController();
  final Map<String, dynamic> arguments;

  int get companyUnitId => arguments['companyUnitId'];

  List<PriceList> _priceLists = [];
  List<PriceList> get priceLists => _priceLists;

  PriceListSearchController(this.arguments);

  Future<void> query() async {
    final query = queryController.text;
    _priceLists = await PriceListRepository.instance.query(
      companyUnitId: companyUnitId,
      priceListId: int.tryParse(query),
      name: query,
    );
  }

  void select(BuildContext context, PriceList select) {
    arguments['priceListId'] = select.priceListId;
    Navigator.pushNamed(context, '/payment_term_search', arguments: arguments);
  }
}
