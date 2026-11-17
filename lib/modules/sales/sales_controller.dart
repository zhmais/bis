import 'dart:async';

import 'package:bis/apis/app/app_api.dart';
import 'package:bis/apis/app/methods/get_orders.dart';
import 'package:bis/database/repositories/company_unit_repository.dart';
import 'package:bis/modules/customer_search/customer_search_arguments.dart';
import 'package:bis/modules/sales/sales_arguments.dart';
import 'package:bis/modules/sales_items/sales_items_arguments.dart';
import 'package:bis/shared/models/company_unit.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/models/order_type.dart';
import 'package:bis/shared/models/representatives.dart';
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/widgets/sort_option_bar/sort_option_bar.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../database/repositories/customer_repository.dart';

enum SalesSortOption {
  dateDesc,
  dateAsc,
  customerAsc,
  valueDesc,
  valueAsc,
  orderIdDesc,
}

extension SalesSortOptionLabel on SalesSortOption {
  String get label {
    switch (this) {
      case SalesSortOption.dateDesc:
        return 'Data mais recente';
      case SalesSortOption.dateAsc:
        return 'Data mais antiga';
      case SalesSortOption.customerAsc:
        return 'Cliente A–Z';
      case SalesSortOption.valueDesc:
        return 'Maior valor';
      case SalesSortOption.valueAsc:
        return 'Menor valor';
      case SalesSortOption.orderIdDesc:
        return 'Número';
    }
  }
}

class SalesController {
  final _streamController = StreamController<List<OrderResponse>?>();
  Stream<List<OrderResponse>?> get stream => _streamController.stream;

  final customerController = TextEditingController();
  final companyUnitController = TextEditingController();
  final orderTypeController = TextEditingController();
  final representativeController = TextEditingController();
  final initDateController = TextEditingController();
  final finalDateController = TextEditingController();

  Customer? customer;
  CompanyUnit? companyUnit;
  OrderType? orderType;
  Representatives? representative;
  DateTime? initDate;
  DateTime? finalDate;
  SalesSortOption sortOption = SalesSortOption.dateDesc;
  List<OrderResponse> _resultsList = [];

  int _results = 0;
  int get results => _results;

  double _totalGross = 0;
  double get totalGross => _totalGross;

  double _total = 0;
  double get total => _total;

  final myVars = Settings();

  void init(SalesArguments? arguments) async {
    if (Settings.instance.isSingleCompany) {
      companyUnit = await CompanyUnitRepository.instance.getSingle();
      companyUnitController.text = companyUnit!.fantasyName;
    }

    //Representante
    representative = new Representatives(idRep: Settings.instance.representativeId, name: Settings.instance.representativeName);
    representativeController.text = representative!.name ?? '';

    //Get date now
    DateTime now = DateTime.now();
    String date = DateFormat('yyyy-MM-dd').format(now);

    if (arguments != null) {
      final result = await CustomerRepository.instance.findByCustomerId(arguments.customer ?? 0);
      customer = result;
      customerController.text = customer!.fantasyName;

      initDate = arguments.dateInitial;
      initDateController.text = DateFormat('dd/MM/yyyy').format(initDate ?? now);
    } else {
      initDate = DateTime.parse(date);
      initDateController.text = DateFormat('dd/MM/yyyy').format(now);
    }

    finalDate = DateTime.parse(date);
    finalDateController.text = DateFormat('dd/MM/yyyy').format(now);

    search();
  }

  Future<void> search() async {
    _streamController.sink.add(null);
    final result = await AppApi.instance.getOrders(companyUnitId: companyUnit?.id, customerId: customer?.customerId, type: orderType?.value, representativeId: representative!.idRep, initDate: initDate, finalDate: finalDate);

    _resultsList = result.statusCode == 200 ? result.orders : [];
    _results = _resultsList.length;
    _totalGross = _resultsList.fold(0, (previousValue, element) => previousValue += element.grossValue ?? 0.0);
    _total = _resultsList.fold(0, (previousValue, element) => previousValue += element.value ?? 0.0);

    _emitSorted();
  }

  void setSortOption(SalesSortOption option) {
    if (sortOption == option) return;
    sortOption = option;
    _emitSorted();
  }

  void _emitSorted() {
    if (_streamController.isClosed) return;
    final sorted = List<OrderResponse>.from(_resultsList)..sort(_compare);
    _streamController.sink.add(sorted);
  }

  int _compare(OrderResponse a, OrderResponse b) {
    switch (sortOption) {
      case SalesSortOption.dateDesc:
        return compareDate(b.issueDate, a.issueDate);
      case SalesSortOption.dateAsc:
        return compareDate(a.issueDate, b.issueDate);
      case SalesSortOption.customerAsc:
        return compareText(a.partnerName, b.partnerName);
      case SalesSortOption.valueDesc:
        return compareNum(b.value, a.value);
      case SalesSortOption.valueAsc:
        return compareNum(a.value, b.value);
      case SalesSortOption.orderIdDesc:
        return compareNum(b.orderId, a.orderId);
    }
  }

  Future<void> searchCustomer(BuildContext context) async {
    final result = await Navigator.pushNamed(context, '/search_customer', arguments: CustomerSearchArguments(showAddButton: false)) as Customer?;
    if (result == null) return;

    customer = result;
    customerController.text = customer!.fantasyName;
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

  Future<void> searchOrderType(BuildContext context) async {
    final result = await Navigator.pushNamed(context, '/search_order_type') as OrderType?;
    if (result == null) return;

    orderType = result;
    orderTypeController.text = orderType!.label;
    search();
  }

  Future<void> searchRepresentantive(BuildContext context) async {
    final result = await Navigator.pushNamed(context, '/search_representative') as Representatives?;
    if (result == null) return;

    representative = result;
    representativeController.text = representative!.name ?? '';
    search();
  }

  void clearRepresentative() {
    representative = new Representatives(idRep: Settings.instance.representativeId, name: Settings.instance.representativeName);
    representativeController.text = representative!.name ?? '';
    search();
  }

  void clearOrderType() {
    orderType = null;
    orderTypeController.text = '';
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

  Future<void> openSale(BuildContext context, OrderResponse order) async {
    await Navigator.pushNamed(context, '/sales_items', arguments: SalesItemsArguments(order: order));
  }

  DateTime get firstDate => DateTime(DateTime.now().year - 10, 1, 1);
  DateTime get lastDate => DateTime(DateTime.now().year + 2, 1, 1);

  closeStream() => _streamController.close();
}
