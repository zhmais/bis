import 'dart:async';

import 'package:bis/apis/app/app_api.dart';
import 'package:bis/apis/app/methods/get_financials.dart';
import 'package:bis/database/repositories/company_unit_repository.dart';
import 'package:bis/database/repositories/customer_repository.dart';
import 'package:bis/modules/customer_search/customer_search_arguments.dart';
import 'package:bis/modules/financial/financial_arguments.dart';
import 'package:bis/shared/models/company_unit.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/settings.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class FinancialsController {
  final _streamController = StreamController<List<FinancialResponse>?>();
  Stream<List<FinancialResponse>?> get stream => _streamController.stream;

  final companyUnitController = TextEditingController();
  final customerController = TextEditingController();
  final initDateController = TextEditingController();
  final finalDateController = TextEditingController();

  CompanyUnit? companyUnit;
  Customer? customer;
  int? customerIdFilter;
  int? representativeIdFilter;
  DateTime? initDate;
  DateTime? finalDate;

  int _results = 0;
  int get results => _results;

  double _totalGross = 0;
  double get totalGross => _totalGross;

  double _total = 0;
  double get total => _total;

  final myVars = Settings();

  void init(FinancialArguments? arguments) async {
    final now = DateTime.now();

    if (arguments != null) {
      customerIdFilter = arguments.customer;
      representativeIdFilter = arguments.representativeId ?? Settings.instance.representativeId;
      if (arguments.customer != null) {
        customer = await CustomerRepository.instance.findByCustomerId(arguments.customer!);
        final name = customer?.displayName.trim() ?? '';
        customerController.text = name.isNotEmpty ? name : '${arguments.customer}';
      }
      // Do pedido: não restringe período nem unidade. Títulos só do representante do pedido.
      initDate = null;
      finalDate = null;
      companyUnit = null;
    } else {
      if (Settings.instance.isSingleCompany) {
        companyUnit = await CompanyUnitRepository.instance.getSingle();
        companyUnitController.text = companyUnit?.fantasyName ?? '';
      }
      initDate = DateTime(now.year - 10, 1, 1);
      initDateController.text = DateFormat('dd/MM/yyyy').format(initDate!);
      finalDate = now;
      finalDateController.text = DateFormat('dd/MM/yyyy').format(finalDate!);
    }

    search();
  }

  String? lastError;

  Future<void> search() async {
    _streamController.sink.add(null);
    lastError = null;
    try {
    final customerId = customer?.customerId ?? customerIdFilter;
    final representativeId = representativeIdFilter ?? await Settings.instance.ensureRepresentativeId();

    var result = await AppApi.instance.getFinancials(
      companyUnitId: companyUnit?.id,
      customerId: customerId,
      initDate: initDate,
      finalDate: finalDate,
      representativeId: representativeId,
    );

    if (result.orders.isEmpty && customerId != null && (companyUnit != null || initDate != null || finalDate != null)) {
      result = await AppApi.instance.getFinancials(
        companyUnitId: null,
        customerId: customerId,
        initDate: null,
        finalDate: null,
        representativeId: representativeId,
      );
    }

    lastError = result.message;
    _results = result.orders.length;
    _totalGross = result.orders.fold<double>(0, (previousValue, element) => previousValue + (element.orderValue ?? 0.0));
    _total = result.orders.fold<double>(0, (previousValue, element) => previousValue + (element.debtorValue ?? 0.0));

    if (!_streamController.isClosed) {
      _streamController.sink.add(result.orders);
    }
    } catch (e) {
      lastError = 'Erro ao consultar: $e';
      if (!_streamController.isClosed) _streamController.sink.add([]);
    }
  }

  Future<void> searchCustomer(BuildContext context) async {
    final result = await Navigator.pushNamed(context, '/search_customer', arguments: CustomerSearchArguments(showAddButton: false)) as Customer?;
    if (result == null) return;

    customer = result;
    customerController.text = customer!.displayName;
    search();
  }

  void clearCustomer() {
    customer = null;
    customerController.text = '';
    search();
  }

  Future<void> searchCompanyUnit(BuildContext context) async {
    final result = await Navigator.pushNamed(context, '/search_company_unit') as CompanyUnit?;
    if (result == null) return;

    companyUnit = result;
    companyUnitController.text = companyUnit!.fantasyName;
    search();
  }

  void clearCompanyUnit() {
    companyUnit = null;
    companyUnitController.text = '';
    search();
  }

  Future<void> setInitialDate(BuildContext context) async {
    final datePicked = await pickDate(context, initDate);
    if (datePicked == null) return;

    initDate = datePicked;
    initDateController.text = DateFormat('dd/MM/yyyy').format(initDate!);
    search();
  }

  void clearInitialDate() {
    initDate = null;
    initDateController.text = '';
    search();
  }

  Future<void> setFinalDate(BuildContext context) async {
    final datePicked = await pickDate(context, finalDate);
    if (datePicked == null) return;

    finalDate = datePicked;
    finalDateController.text = DateFormat('dd/MM/yyyy').format(finalDate!);
    search();
  }

  void clearFinalDate() {
    finalDate = null;
    finalDateController.text = '';
    search();
  }

  Future<DateTime?> pickDate(BuildContext context, DateTime? initialDate) async {
    return await showDatePicker(
      context: context,
      initialDate: initialDate ?? DateTime.now(),
      firstDate: firstDate,
      cancelText: '❌ CANCELAR',
      confirmText: '✅ OK',
      lastDate: lastDate,
      locale: const Locale('pt', 'BR'),
    );
  }

  DateTime get firstDate => DateTime(DateTime.now().year - 10, 1, 1);
  DateTime get lastDate => DateTime(DateTime.now().year + 2, 1, 1);

  closeStream() => _streamController.close();
}
