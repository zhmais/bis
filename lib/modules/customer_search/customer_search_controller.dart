import 'dart:async';

import 'package:bis/database/repositories/customer_repository.dart';
import 'package:bis/shared/cache/cache_controller.dart';
import 'package:bis/modules/order_type_search/order_type_search_arguments.dart';
import 'package:bis/shared/models/city.dart';
import 'package:bis/shared/models/company_unit.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/models/estate.dart';
import 'package:bis/shared/models/order_item.dart';
import 'package:bis/shared/widgets/sort_option_bar/sort_option_bar.dart';
import 'package:flutter/material.dart';

enum CustomerSortOption {
  nameAsc,
  nameDesc,
  codeAsc,
  cityAsc,
  delayedFirst,
}

extension CustomerSortOptionLabel on CustomerSortOption {
  String get label {
    switch (this) {
      case CustomerSortOption.nameAsc:
        return 'Nome A–Z';
      case CustomerSortOption.nameDesc:
        return 'Nome Z–A';
      case CustomerSortOption.codeAsc:
        return 'Código';
      case CustomerSortOption.cityAsc:
        return 'Cidade';
      case CustomerSortOption.delayedFirst:
        return 'Em atraso primeiro';
    }
  }
}

class CustomerSearchController {
  final _streamController = StreamController<List<Customer>?>();
  Stream<List<Customer>?> get stream => _streamController.stream;

  final queryController = TextEditingController();
  final estateController = TextEditingController();
  final cityController = TextEditingController();

  Estate? estate;
  City? city;
  CustomerSortOption sortOption = CustomerSortOption.nameAsc;
  List<Customer> _results = [];

  void query({String? query}) async {
    _streamController.sink.add(null);
    await CacheController.instance.ensureCustomers();
    final result = await CustomerRepository.instance.query(
      customerId: int.tryParse(query ?? ''),
      uf: estate?.uf,
      cityName: city?.name,
      socialName: query,
      fantasyName: query,
      document: query != null ? query.replaceAll('.', '').replaceAll('/', '').replaceAll('-', '') : '',
    );
    _results = result;
    _emitSorted();
  }

  void setSortOption(CustomerSortOption option) {
    if (sortOption == option) return;
    sortOption = option;
    _emitSorted();
  }

  void _emitSorted() {
    if (_streamController.isClosed) return;
    final sorted = List<Customer>.from(_results)..sort(_compare);
    _streamController.sink.add(sorted);
  }

  int _compare(Customer a, Customer b) {
    switch (sortOption) {
      case CustomerSortOption.nameAsc:
        return compareText(a.displayName, b.displayName);
      case CustomerSortOption.nameDesc:
        return compareText(b.displayName, a.displayName);
      case CustomerSortOption.codeAsc:
        return compareNum(a.customerId ?? a.id, b.customerId ?? b.id);
      case CustomerSortOption.cityAsc:
        final byCity = compareText('${a.cityName}/${a.uf}', '${b.cityName}/${b.uf}');
        return byCity != 0 ? byCity : compareText(a.displayName, b.displayName);
      case CustomerSortOption.delayedFirst:
        final byDelay = compareNum(b.quantTitlesDelay, a.quantTitlesDelay);
        return byDelay != 0 ? byDelay : compareText(a.displayName, b.displayName);
    }
  }

  void clearSearch() {
    queryController.text = '';
    query();
  }

  Future<void> searchEstate(BuildContext context) async {
    final result = await Navigator.pushNamed(context, '/search_estate') as Estate?;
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
    final result = await Navigator.pushNamed(context, '/search_city', arguments: estate?.uf) as City?;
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

  Future<void> select(BuildContext context, Customer select, {List<OrderItem>? items, String? route, CompanyUnit? companyUnit}) async {
    switch (route) {
      case '/customer_register':
        await Navigator.pushNamed(context, route!, arguments: select);
        break;
      case '/search_order_type':
        final arguments = OrderTypeSearchArguments(onSelectPushToRoute: '/price_list_search', companyUnit: companyUnit, customer: select, items: items, type: 'P');
        await Navigator.pushNamed(context, route!, arguments: arguments);
        break;
      default:
        Navigator.pop(context, select);
        break;
    }
  }

  closeStream() => _streamController.close();
}
