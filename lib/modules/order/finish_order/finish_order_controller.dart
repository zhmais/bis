import 'package:bis/apis/app/app_api.dart';
import 'package:bis/database/repositories/company_unit_repository.dart';
import 'package:bis/database/repositories/customer_repository.dart';
import 'package:bis/database/repositories/order_item_repository.dart';
import 'package:bis/database/repositories/order_repository.dart';
import 'package:bis/database/repositories/payment_term_repository.dart';
import 'package:bis/database/repositories/price_list_repository.dart';
import 'package:bis/shared/models/company_unit.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/models/order.dart';
import 'package:bis/shared/models/order_item.dart';
import 'package:bis/shared/models/payment_term.dart';
import 'package:bis/shared/models/price_list.dart';
import 'package:bis/shared/services/order_service.dart';
import 'package:bis/shared/widgets/alert_dialog/alert_dialog_widget.dart';
import 'package:bis/shared/widgets/future_progress_dialog/future_progress_dialog_widget.dart';
import 'package:flutter/material.dart';
import 'package:bis/extensions/double_extensions.dart';
import 'package:share_plus/share_plus.dart';

class FinishOrderController {
  final OrderService orderService = OrderService();
  late TextEditingController noteController;

  Order? _order;
  Order get order => _order!;

  List<OrderItem>? _items;
  List<OrderItem> get items => _items!;

  CompanyUnit? _companyUnit;
  CompanyUnit get companyUnit => _companyUnit!;

  Customer? _customer;
  Customer get customer => _customer!;

  PriceList? _priceList;
  PriceList get priceList => _priceList!;

  PaymentTerm? _paymentTerm;
  PaymentTerm get paymentTerm => _paymentTerm!;

  Future<void> init(int orderId) async {
    _order = await OrderRepository.instance.findById(orderId) as Order;
    _items = await OrderItemRepository.instance.findByOrderId(orderId);

    _companyUnit =
        await CompanyUnitRepository.instance.findById(order.companyUnitId);
    _customer =
        await CustomerRepository.instance.findByCustomerId(order.customerId);
    _priceList =
        await PriceListRepository.instance.findByPriceListId(order.priceListId);
    _paymentTerm = await PaymentTermRepository.instance
        .findByPaymentTermId(order.paymentTermId);

    noteController = TextEditingController(text: order.note ?? '');
  }

  double get sumItems => items.fold(
      0.0,
      (double previousValue, element) =>
          previousValue +
          (element.salePrice * element.quantity).roundDecimal(4));

  double get total => (sumItems - order.discountValue).roundDecimal(2);

  Future<void> onWillPop() async {
    _order = order.copyWith(note: noteController.text);
    await OrderRepository.instance.update(order);
  }

  Future<void> saveAndSend(BuildContext context) async {
    _order = order.copyWith(note: noteController.text);
    await OrderRepository.instance.update(order);

    final data = {
      'id_empresa': order.companyUnitId,
      'id_cliente': order.customerId,
      'id_rep': order.representativeId,
      'id_usuario': order.representativeId,
      'id_cond_pagto': order.paymentTermId,
      'preco_desconto': order.discountValue,
      'observacao': order.note,
      'itens': items
          .map((e) => {
                'id_produto': e.productId,
                'quant': e.quantity,
                'preco_tabela': e.tagPrice,
                'preco_desc': e.discountValue,
                'preco_liquido': e.salePrice
              })
          .toList()
    };

    try {
      final orderId = await FutureProgressDialogWidget.show(
          context, AppApi.instance.postOrder(data));

      await OrderRepository.instance.updateId(order, orderId);
      _order = order.copyWith(id: orderId, synced: true, draft: false);
      await OrderRepository.instance.update(order);

      for (var item in items) {
        item = item.copyWith(orderId: orderId);
        await OrderItemRepository.instance.update(item);
      }

      await AlertDialogWidget.show(
        context: context,
        title: 'Pedido',
        message: 'O pedido foi enviado com sucesso',
        negativeActionLabel: 'Compartilhar',
        negativeAction: () async {
          await Share.share(orderService.getTextShare(
            order,
            items,
            customer,
            companyUnit,
            priceList,
            paymentTerm,
          ));
          Navigator.popUntil(context, ModalRoute.withName('/orders'));
        },
        positiveActionLabel: 'Fechar',
        positiveAction: () =>
            Navigator.popUntil(context, ModalRoute.withName('/orders')),
      );
    } catch (e) {
      await AlertDialogWidget.show(
        context: context,
        title: 'Oops',
        message:
            'Não conseguimos enviar o pedido agora, mas não se preocupe, seu pedido está salvo e você pode enviar a qualquer momento na tela de pedidos.',
        positiveActionLabel: 'Ok',
        positiveAction: () =>
            Navigator.popUntil(context, ModalRoute.withName('/orders')),
      );
    }
  }
}
