import 'package:bis/database/repositories/company_unit_repository.dart';
import 'package:bis/database/repositories/customer_repository.dart';
import 'package:bis/database/repositories/order_item_repository.dart';
import 'package:bis/database/repositories/order_repository.dart';
import 'package:bis/database/repositories/payment_term_repository.dart';
import 'package:bis/database/repositories/price_list_repository.dart';
import 'package:bis/database/repositories/product_repository.dart';
import 'package:bis/shared/models/company_unit.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/models/order.dart';
import 'package:bis/shared/models/order_item.dart';
import 'package:bis/shared/models/payment_term.dart';
import 'package:bis/shared/models/price_list.dart';
import 'package:flutter/material.dart';
import 'package:bis/extensions/double_extensions.dart';
import 'package:intl/intl.dart';

class OrderOrderController {
  final Map<String, dynamic> arguments;

  Order? _order;
  Order get order => _order!;

  List<OrderItem>? _items;
  List<OrderItem> get items => _items!;
  set items(List<OrderItem> value) => _items = value;

  CompanyUnit? _companyUnit;
  CompanyUnit get companyUnit => _companyUnit!;

  Customer? _customer;
  Customer get customer => _customer!;

  PriceList? _priceList;
  PriceList get priceList => _priceList!;

  PaymentTerm? _paymentTerm;
  PaymentTerm get paymentTerm => _paymentTerm!;

  double total = 0.0;
  bool loaded = false;

  OrderOrderController(this.arguments);

  Future<void> init() async {
    if (loaded) return;

    _order = await OrderRepository.instance.findById(arguments['orderId']);
    _items =
        await OrderItemReository.instance.findByOrderId(arguments['orderId']);
    _companyUnit = await CompanyUnitRepository.instance
        .findById(arguments['companyUnitId']);
    _customer =
        await CustomerRepository.instance.findById(arguments['customerId']);
    _priceList =
        await PriceListRepository.instance.findById(arguments['priceListId']);
    _paymentTerm = await PaymentTermRepository.instance
        .findById(arguments['paymentTermId']);

    updateTotal();
    loaded = true;
  }

  Future<void> searchProduct(BuildContext context) async {
    final arguments = {
      'companyUnitId': companyUnit.id,
      'priceListId': priceList.id,
      'totalOrder': total
    };

    final result = await Navigator.pushNamed(context, '/product_search',
        arguments: arguments) as Map<String, dynamic>?;

    if (result != null) {
      final product =
          await ProductRepository.instance.findById(result['productId']);

      final orderItem = OrderItem(
        orderId: order.id!,
        productId: product!.id,
        productName: product.name,
        brandName: product.brandName,
        familyName: product.familyName,
        quantity: (result['quantity'] as int).toDouble(),
        tagPrice: result['tagPrice'],
        discountValue: result['discountValue'],
        salePrice: result['salePrice'],
      );

      await OrderItemReository.instance.insert(orderItem);
      await updateItems();
      updateTotal();
    }
  }

  Future<void> updateItems() async {
    items = await OrderItemReository.instance.findByOrderId(order.id!);
  }

  void updateTotal() {
    total = items.fold(
        0.0,
        (double previousValue, element) =>
            previousValue +
            (element.salePrice * element.quantity).roundDecimal(4));
  }

  void addItem(OrderItem item) => items.add(item);
  void removeItem(OrderItem item) => items.remove(item);

  String formatTwoDigit(dynamic value) {
    return NumberFormat.currency(locale: 'pt_BR', name: '', decimalDigits: 2)
        .format(value);
  }
}
