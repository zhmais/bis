import 'dart:async';

import 'package:bis/database/repositories/customer_repository.dart';
import 'package:bis/modules/price_list_search/price_list_search_arguments.dart';
import 'package:bis/shared/models/city.dart';
import 'package:bis/shared/models/company_unit.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/models/estate.dart';
import 'package:flutter/material.dart';

class CustomerSearchController {
  final _streamController = StreamController<List<Customer>?>();
  Stream<List<Customer>?> get stream => _streamController.stream;

  final queryController = TextEditingController();
  final estateController = TextEditingController();
  final cityController = TextEditingController();

  Estate? estate;
  City? city;

  void query({String? query}) async {
    _streamController.sink.add(null);
    final result = await CustomerRepository.instance.query(
      customerId: int.tryParse(query ?? ''),
      uf: estate?.uf,
      cityName: city?.name,
      socialName: query,
      fantasyName: query,
    );
    _streamController.sink.add(result);
  }

  void clearSearch() {
    queryController.text = '';
    query();
  }

  Future<void> searchEstate(BuildContext context) async {
    final result =
        await Navigator.pushNamed(context, '/search_estate') as Estate?;
    if (result == null) return;

    estate = result;
    estateController.text = estate!.name;
    query();
  }

  void clearEstate() {
    estate = null;
    estateController.text = '';
    query();
  }

  Future<void> searchCity(BuildContext context) async {
    final result = await Navigator.pushNamed(context, '/search_city',
        arguments: estate?.uf) as City?;
    if (result == null) return;

    city = result;
    cityController.text = city!.name;
    query();
  }

  Future<void> clearCity() async {
    city = null;
    cityController.text = '';
    query();
  }

  Future<void> select(
    BuildContext context,
    Customer select, {
    String? route,
    CompanyUnit? companyUnit,
  }) async {
    switch (route) {
      case '/customer_register':
        await Navigator.pushNamed(context, route!, arguments: select);
        break;
      case '/price_list_search':
        final arguments = PriceListSearchArguments(
            onSelectPushToRoute: '/payment_term_search',
            companyUnit: companyUnit,
            customer: select);
        await Navigator.pushNamed(context, route!, arguments: arguments);
        break;
      default:
        Navigator.pop(context, select);
        break;
    }
  }

  closeStream() => _streamController.close();
}
