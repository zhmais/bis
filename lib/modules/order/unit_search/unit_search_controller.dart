import 'package:bis/database/repositories/company_unit_repository.dart';
import 'package:bis/shared/models/company_unit.dart';
import 'package:flutter/material.dart';

class UnitSearchController {
  final queryController = TextEditingController();

  List<CompanyUnit> _units = [];
  List<CompanyUnit> get units => _units;

  Future<void> search() async {
    final query = queryController.text;
    _units = await CompanyUnitRepository.instance
        .query(socialName: query, fantasyName: query, document: query);
  }

  void select(BuildContext context, CompanyUnit select) {
    final Map<String, dynamic> arguments = {'companyUnitId': select.id};
    Navigator.pushNamed(context, '/customer_search', arguments: arguments);
  }
}
