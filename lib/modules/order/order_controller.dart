import 'dart:io';

import 'package:bis/database/repositories/company_unit_repository.dart';
import 'package:bis/database/repositories/customer_repository.dart';
import 'package:bis/database/repositories/order_item_repository.dart';
import 'package:bis/database/repositories/order_repository.dart';
import 'package:bis/database/repositories/payment_term_repository.dart';
import 'package:bis/database/repositories/price_list_repository.dart';
import 'package:bis/database/repositories/product_brand_repository.dart';
import 'package:bis/database/repositories/product_family_repository.dart';
import 'package:bis/database/repositories/product_repository.dart';
import 'package:bis/extensions/numeric_text_editing_controller.dart';
import 'package:bis/shared/models/company_unit.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/models/order.dart';
import 'package:bis/shared/models/order_item.dart';
import 'package:bis/shared/models/payment_term.dart';
import 'package:bis/shared/models/price_list.dart';
import 'package:bis/shared/models/product.dart';
import 'package:bis/shared/utils.dart';
import 'package:bis/shared/widgets/alert_dialog/alert_dialog_widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:bis/extensions/double_extensions.dart';

class OrderController {
  final Map<String, dynamic> arguments;

  late NumericTextEditingController discountPercentageController;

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

  late double discountPercentage;
  late double totalTagPrice;
  late double totalDiscount;
  late double total;
  late bool canEdit;
  bool loaded = false;

  OrderController(this.arguments) {
    discountPercentage = (arguments['discountPercentage'] as double?) ?? 0.0;
    total = (arguments['total'] as double?) ?? 0.0;
    totalTagPrice = (arguments['totalTagPrice'] as double?) ?? 0.0;
    totalDiscount = (arguments['totalDiscount'] as double?) ?? 0.0;
    canEdit = (arguments['canEdit'] as bool?) ?? true;

    print(arguments);
  }

  Future<void> init() async {
    if (loaded) return;

    discountPercentageController = NumericTextEditingController(
        text: Utils.currencyFormatTwoDigit(discountPercentage,
            showSymbol: false));

    _order = await OrderRepository.instance.findById(arguments['orderId']);
    _items =
        await OrderItemRepository.instance.findByOrderId(arguments['orderId']);
    _companyUnit =
        await CompanyUnitRepository.instance.findById(order.companyUnitId);
    _customer =
        await CustomerRepository.instance.findByCustomerId(order.customerId);
    _priceList =
        await PriceListRepository.instance.findByPriceListId(order.priceListId);
    _paymentTerm = await PaymentTermRepository.instance
        .findByPaymentTermId(order.paymentTermId);

    // updateTotals();
    loaded = true;
  }

  Future<void> addItem(BuildContext context) async {
    final brands = await ProductBrandRepository.instance
        .findByCompanyUnitId(companyUnit.id);
    final families = await ProductFamilyRepository.instance
        .findByCompanyUnitId(companyUnit.id);

    final arguments = {
      'companyUnitId': companyUnit.id,
      'priceListId': priceList.priceListId,
      'totalOrder': sumItems,
      'orderDiscountPercentage': discountPercentage,
      'brands': brands,
      'families': families
    };

    final result = await Navigator.pushNamed(context, '/product_search',
        arguments: arguments) as Map<String, dynamic>?;

    if (result == null) return;

    final product =
        await ProductRepository.instance.findById(result['productId']);

    final orderItem = OrderItem(
      orderId: order.id!,
      productId: product!.id,
      productName: product.name,
      brandName: product.brandName,
      familyName: product.familyName,
      quantity: result['quantity'],
      tagPrice: result['tagPrice'],
      discountValue: result['discountValue'],
      salePrice: result['salePrice'],
    );

    await OrderItemRepository.instance.insert(orderItem);
    await updateItems();
    updateTotals();
  }

  Future<void> editItem(BuildContext context, OrderItem item) async {
    final product =
        await ProductRepository.instance.findById(item.productId) as Product;

    final arguments = {
      'name': product.name,
      'stock': product.stock,
      'tagPrice': product.tagPrice,
      'quantity': item.quantity,
      'salePrice': item.salePrice,
      'discountPercentage':
          ((item.discountValue / product.tagPrice) * 100).roundDecimal(2),
      'discountValue': item.discountValue,
      'totalOrder': sumItems,
      'orderDiscountPercentage': discountPercentage,
      'totalItemOrigin': item.salePrice * item.quantity
    };

    final result =
        await Navigator.pushNamed(context, '/order_item', arguments: arguments)
            as Map<String, dynamic>?;

    if (result == null) return;

    item = item.copyWith(
        quantity: result['quantity'],
        discountValue: result['discountValue'],
        salePrice: result['salePrice']);
    await OrderItemRepository.instance.update(item);
    await updateItems();
    updateTotals();
  }

  Future<void> removeItem(OrderItem item) async {
    await OrderItemRepository.instance.delete(item);
    await updateItems();
    updateTotals();
  }

  Future<void> updateItems() async {
    items = await OrderItemRepository.instance.findByOrderId(order.id!);
  }

  Future<void> cancel(BuildContext context) async {
    final title = Text('Cancelar Pedido');
    final content = Text(
        'Confirma que deseja cancelar o pedido?\nAs informações inseridas até aqui não serão salvas.');
    final noButton = TextButton(
      child: Text('Não'),
      onPressed: () => Navigator.pop(context),
    );
    final yesButton = TextButton(
      child: Text('Sim'),
      onPressed: () async {
        await OrderRepository.instance.delete(order);
        for (final item in items)
          await OrderItemRepository.instance.delete(item);
        Navigator.popUntil(context, ModalRoute.withName('/orders'));
      },
    );

    Platform.isIOS
        ? showCupertinoDialog(
            barrierDismissible: false,
            context: context,
            builder: (context) {
              return CupertinoAlertDialog(
                title: title,
                content: content,
                actions: [noButton, yesButton],
              );
            })
        : showDialog(
            barrierDismissible: false,
            context: context,
            builder: (context) {
              return AlertDialog(
                title: title,
                content: content,
                actions: [noButton, yesButton],
              );
            });
  }

  Future<void> finish(BuildContext context) async {
    if (items.isEmpty) {
      AlertDialogWidget.show(
          context: context,
          title: 'Oops',
          message: 'Adicione produtos ao pedido para prosseguir',
          positiveActionLabel: 'Ok',
          positiveAction: () => Navigator.pop(context));
      return;
    }

    _order = order.copyWith(
      discountValue: (sumItems - total).roundDecimal(2),
      discountPercentage: discountPercentage.roundDecimal(2),
      itensCount: itemsCount,
      total: total,
    );
    await OrderRepository.instance.update(order);
    await Navigator.pushNamed(context, '/finish_order', arguments: order.id);

    // o pedido é recarregado para não perder a observação
    _order = await OrderRepository.instance.findById(order.id!);
  }

  void discountPercentageChanged(String value) {
    discountPercentage = Utils.toDouble(value);
    updateTotals();
  }

  int get itemsCount => items.length;

  double get sumItems => items.fold(
      0.0,
      (double previousValue, element) =>
          previousValue +
          (element.salePrice * element.quantity).roundDecimal(4));

  void updateTotals() {
    updateTotalTagPrice();
    updateTotalDiscount();
    updateTotal();
  }

  void updateTotal() {
    total = sumItems;
    if (discountPercentage > 0) {
      total = total - ((total * discountPercentage) / 100);
    }
  }

  void updateTotalTagPrice() {
    totalTagPrice = items.fold(
        0.0,
        (previousValue, element) =>
            previousValue + (element.tagPrice * element.quantity));
  }

  void updateTotalDiscount() {
    totalDiscount = items.fold(
        0.0,
        (previousValue, element) =>
            previousValue + (element.discountValue * element.quantity));
  }

  String shareText() {
    var shareText = """BIS - Pedido de Venda
---------------------------------------
Unidade: ${companyUnit.id} - ${companyUnit.fantasyName}
Cliente: ${customer.customerId} - ${customer.fantasyName}
Tabela de Preço: ${priceList.priceListId} - ${priceList.name}
Condição de Pagamento: ${paymentTerm.paymentTermId} - ${paymentTerm.name}
Desconto: ${Utils.decimalFormat(order.discountPercentage, decimals: 2)}%

---------------------------------------
Itens
---------------------------------------

""";

    for (final i in items) {
      shareText += """${i.quantity}x ${i.productId} - ${i.productName}
Marca: ${i.brandName}
Familia: ${i.familyName}

Preço de Tabela:   ${Utils.currencyFormatTwoDigit(i.tagPrice * i.quantity)}
Valor de Desconto: ${Utils.currencyFormatTwoDigit(i.discountValue * i.quantity)}
Preço Liquido:     ${Utils.currencyFormatTwoDigit((i.tagPrice * i.quantity) - (i.discountValue * i.quantity))}

""";

      if (items.last != i) {
        shareText += """---------------------------------------

""";
      }
    }

    shareText += """---------------------------------------
Total
---------------------------------------
Tabela:   ${Utils.currencyFormatTwoDigit(totalTagPrice)}
Desconto: ${Utils.currencyFormatTwoDigit(totalDiscount)}
Liquido:  ${Utils.currencyFormatTwoDigit(total)}
""";

    return shareText;
  }
}
