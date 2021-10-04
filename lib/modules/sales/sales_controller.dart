import 'package:bis/apis/app/methods/get_orders.dart';
import 'package:bis/modules/sales/sales_bloc.dart';
import 'package:bis/shared/models/company_unit.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/models/order_type.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SalesController {
  final salesBloc = SalesBloc();

  final customerController = TextEditingController();
  final companyUnitController = TextEditingController();
  final orderTypeController = TextEditingController();
  final initDateController = TextEditingController();
  final finalDateController = TextEditingController();

  Customer? customer;
  CompanyUnit? companyUnit;
  OrderType? orderType;
  DateTime? initDate;
  DateTime? finalDate;

  List<OrderResponse> orders = [];

  void search() {
    salesBloc.search(
      companyUnitId: companyUnit?.id,
      customerId: customer?.customerId,
      type: orderType?.value,
      initDate: initDate,
      finalDate: finalDate,
    );
  }

  Future<void> searchCustomer(BuildContext context) async {
    final result =
        await Navigator.pushNamed(context, '/search_customer') as Customer?;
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
    final result = await Navigator.pushNamed(context, '/search_company_unit')
        as CompanyUnit?;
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
    final result =
        await Navigator.pushNamed(context, '/search_order_type') as OrderType?;
    if (result == null) return;

    orderType = result;
    orderTypeController.text = orderType!.label;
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

  Future<DateTime?> pickDate(
      BuildContext context, DateTime? initialDate) async {
    return await showDatePicker(
      context: context,
      initialDate: initialDate ?? DateTime.now(),
      firstDate: firstDate,
      lastDate: lastDate,
      locale: const Locale('pt', 'BR'),
    );
  }

  DateTime get firstDate => DateTime(DateTime.now().year - 10, 1, 1);
  DateTime get lastDate => DateTime(DateTime.now().year + 2, 1, 1);
}
