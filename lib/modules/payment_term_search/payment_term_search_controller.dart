import 'package:bis/database/repositories/customer_payment_term_repository.dart';
import 'package:bis/database/repositories/order_repository.dart';
import 'package:bis/database/repositories/payment_term_repository.dart';
import 'package:bis/modules/order_register/order_arguments.dart';
import 'package:bis/modules/payment_term_search/payment_term_search_arguments.dart';
import 'package:bis/shared/models/company_unit.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/models/order.dart';
import 'package:bis/shared/models/payment_term.dart';
import 'package:bis/shared/models/price_list.dart';
import 'package:bis/shared/settings.dart';
import 'package:flutter/material.dart';

class PaymentTermSearchController {
  final queryController = TextEditingController();

  late Customer _customer;

  List<PaymentTerm> _paymentTerms = [];
  List<PaymentTerm> get paymentTerms => _paymentTerms;

  PaymentTermSearchController(PaymentTermSearchArguments arguments) {
    _customer = arguments.customer!;
  }

  Future<void> query(int companyUnitId) async {
    final customerPaymentTerms = await CustomerPaymentTermRepository.instance
        .findByCustomerId(_customer.customerId!);
    final List<int> permittedIds = customerPaymentTerms.isEmpty
        ? []
        : customerPaymentTerms.map((e) => e.paymentTermId).toList();

    final query = queryController.text;
    if (permittedIds.isEmpty) {
      _paymentTerms = await PaymentTermRepository.instance.query(
        companyUnitId: companyUnitId,
        paymentTermId: int.tryParse(query),
        name: query,
      );
    } else {
      _paymentTerms = await PaymentTermRepository.instance.queryPermitted(
        companyUnitId: companyUnitId,
        permittedIds: permittedIds,
        paymentTermId: int.tryParse(query),
        name: query,
      );
    }
  }

  Future<void> select(
    BuildContext context,
    PaymentTerm select, {
    String? route,
    CompanyUnit? companyUnit,
    Customer? customer,
    PriceList? priceList,
  }) async {
    switch (route) {
      case '/order':
        createAndOpenOrder(
            context, companyUnit!, customer!, priceList!, select);
        break;
      default:
        Navigator.pop(context, select);
        break;
    }
  }

  void createAndOpenOrder(
    BuildContext context,
    CompanyUnit companyUnit,
    Customer customer,
    PriceList priceList,
    PaymentTerm paymentTerm,
  ) async {
    var order = Order(
      companyUnitId: companyUnit.id,
      representativeId: Settings.instance.representativeId!,
      representativeOrderId: Settings.instance.representativeId!,
      customerId: customer.customerId!,
      customerFantasyName: customer.fantasyName,
      userId: Settings.instance.representativeId!,
      priceListId: priceList.priceListId,
      paymentTermId: paymentTerm.paymentTermId,
      paymentTermName: paymentTerm.name,
      discountValue: 0.0,
      discountPercentage: 0.0,
      itensCount: 0,
      total: 0.0,
      type: 'V',
      draft: true,
      synced: false,
    );
    final orderId = await OrderRepository.instance.insert(order);
    order = order.copyWith(id: orderId);

    await Navigator.pushNamed(context, '/order',
        arguments: OrderArguments(order: order));
  }
}
