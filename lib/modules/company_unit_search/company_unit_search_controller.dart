import 'dart:async';

import 'package:bis/database/repositories/company_unit_repository.dart';
import 'package:bis/modules/customer_search/customer_search_arguments.dart';
import 'package:bis/shared/models/company_unit.dart';
import 'package:flutter/cupertino.dart';

class CompanyUnitSearchController {
  final queryController = TextEditingController();

  final _streamController = StreamController<List<CompanyUnit>?>();
  Stream<List<CompanyUnit>?> get stream => _streamController.stream;

  void query({String? query}) async {
    _streamController.sink.add(null);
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

  void select(BuildContext context, CompanyUnit selection, {String? route}) {
    switch (route) {
      case '/search_customer':
        Navigator.pushNamed(context, route!,
            arguments: CustomerSearchArguments(
              onSelectPushToRoute: '/price_list_search',
              companyUnit: selection,
              showAddButton: false,
            ));
        break;
      default:
        Navigator.pop(context, selection);
    }
  }

  closeStream() => _streamController.close();
}
