import 'dart:async';

import 'package:bis/database/repositories/company_unit_repository.dart';
import 'package:bis/shared/cache/cache_controller.dart';
import 'package:bis/modules/customer_search/customer_search_arguments.dart';
import 'package:bis/shared/models/company_unit.dart';
import 'package:bis/shared/models/order_item.dart';
import 'package:flutter/cupertino.dart';

class CompanyUnitSearchController {
  final queryController = TextEditingController();

  final _streamController = StreamController<List<CompanyUnit>?>();
  Stream<List<CompanyUnit>?> get stream => _streamController.stream;

  void query({String? query}) async {
    _streamController.sink.add(null);
    await CacheController.instance.ensureCompanyUnits();
    final result = await CompanyUnitRepository.instance.query(
      id: int.tryParse(query ?? ''),
      socialName: query,
      fantasyName: query,
    );
    _streamController.sink.add(result);
  }

  void clearSearch() {
    queryController.text = '';
    query();
  }

  void select(BuildContext context, CompanyUnit selection, {List<OrderItem>? items, String? route}) {
    switch (route) {
      case '/search_customer':
        Navigator.pushNamed(context, route!,
            arguments: CustomerSearchArguments(
              onSelectPushToRoute: '/search_order_type',
              companyUnit: selection,
              items: items,
              showAddButton: false,
            ));
        break;
      default:
        Navigator.pop(context, selection);
    }
  }

  closeStream() => _streamController.close();
}
