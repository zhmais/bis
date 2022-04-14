import 'dart:io';

import 'package:bis/apis/app/app_api.dart';
import 'package:bis/apis/app/methods/post_order.dart';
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
import 'package:bis/shared/models/order_type.dart';
import 'package:bis/shared/models/payment_term.dart';
import 'package:bis/shared/models/price_list.dart';
import 'package:bis/shared/services/order_service.dart';
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/utils.dart';
import 'package:bis/shared/widgets/alert_dialog/alert_dialog_widget.dart';
import 'package:bis/shared/widgets/future_progress_dialog/future_progress_dialog_widget.dart';
import 'package:flutter/material.dart';
import 'package:bis/extensions/double_extensions.dart';
import 'package:intl/intl.dart';

class FinishOrderController {
  final formKey = GlobalKey<FormState>();
  late TextEditingController noteController;
  final OrderService orderService = OrderService();

  late double totalTagPrice = 0;
  late double totalDiscount = 0;
  late double total = 0;

  String? photoPath01;
  bool get hasPhoto01 => photoPath01 != null && photoPath01 != "";
  File get photo01 => File(photoPath01!);

  String? photoPath02;
  bool get hasPhoto02 => photoPath02 != null && photoPath02 != "";
  File get photo02 => File(photoPath02!);

  String? note;

  Order? _order;
  Order get order => _order!;

  List<OrderItem>? _items;
  List<OrderItem> get items => _items!;

  CompanyUnit? _companyUnit;
  CompanyUnit get companyUnit => _companyUnit!;

  Customer? _customer;
  Customer get customer => _customer!;

  OrderType? _orderType;
  OrderType get orderType => _orderType!;

  PriceList? _priceList;
  PriceList get priceList => _priceList!;

  PaymentTerm? _paymentTerm;
  PaymentTerm get paymentTerm => _paymentTerm!;

  Future<void> init(int orderId) async {
    _order = await OrderRepository.instance.findById(orderId) as Order;
    _items = await OrderItemRepository.instance.findByOrderId(orderId);

    _companyUnit = await CompanyUnitRepository.instance.findById(order.companyUnitId);
    _orderType = OrderType.find(_order!.type ?? '');
    _customer = await CustomerRepository.instance.findByCustomerId(order.customerId);
    _priceList = await PriceListRepository.instance.findByPriceListId(order.priceListId);
    _paymentTerm = await PaymentTermRepository.instance.findByPaymentTermId(order.paymentTermId);

    noteController = TextEditingController(text: order.note ?? '');

    //Get photos
    photoPath01 = photoPath01 ?? _order!.photo01;
    photoPath02 = photoPath02 ?? _order!.photo02;

    totalTagPrice = sumItems;
    totalDiscount = order.discountValue;
    total = totalTagPrice - totalDiscount;
  }

  String? noteValidator(String? value) => Settings.instance.orderNoteRequired
      ? value?.isEmpty ?? true
          ? 'Por favor, informe observação sobre o pedido'
          : null
      : null;

  double get sumItems => items.fold(0.0, (double previousValue, element) => previousValue + (element.salePrice * element.quantity).roundDecimal(4));

  //double get total => (sumItems - order.discountValue).roundDecimal(2);

  Future<void> onWillPop() async {
    _order = order.copyWith(note: noteController.text);
    await OrderRepository.instance.update(order);
  }

  Future<void> saveAndSend(BuildContext context, bool send, bool finish) async {
    if (finish == true) {
      if (!formKey.currentState!.validate()) {
        return;
      }

      if (send == true && order.type == 'V' && Settings.instance.hasOrderMinimunValue && (total < Settings.instance.orderMinimunValue)) {
        notifyOrder(context, '💰 Valor mínimo', 'Para enviar o pedido, por gentileza realize o valor mínimo de ${Utils.currencyFormatTwoDigit(Settings.instance.orderMinimunValue)}');
        return;
      }
    }

    _order = order.copyWith(
      priceListCode: _priceList!.code.toString(),
      priceListName: _priceList!.name,
      companyUnitName: _companyUnit!.fantasyName,
      typeName: _orderType!.label,
      note: noteController.text,
      dateCreated: DateTime.now(),
      photo01: photoPath01,
      photo02: photoPath02,
    );
    await OrderRepository.instance.update(order);

    if (finish == true) {
      //Orçamento
      if (order.type == 'O') {
        await AlertDialogWidget.show(
          context: context,
          title: '🗒️ Orçamento',
          message: 'Orçamento salvo com sucesso',
          negativeActionLabel: '📤 Compartilhar',
          negativeAction: () async => await orderService.share(context, order, items, customer, companyUnit, priceList, paymentTerm),
          positiveActionLabel: '✅ OK',
          positiveAction: () => Navigator.pushNamedAndRemoveUntil(context, '/orders', ModalRoute.withName('/home')),
        );
      } else {
        if (send == true) {
          final data = {
            'id_empresa': order.companyUnitId,
            'id_cliente': order.customerId,
            'id_rep': order.representativeId,
            'id_usuario': order.representativeId,
            'id_cond_pagto': order.paymentTermId,
            'preco_desconto': order.discountValue,
            'observacao': order.note,
            'dt_pedido': DateFormat('dd-MM-yyyy HH:mm:ss').format(order.dateCreated!),
            'tipo_movimento': order.type,
            'itens': items.map((e) => {'id_produto': e.productId, 'quant': e.quantity, 'preco_tabela': e.tagPrice, 'preco_desc': e.discountValue, 'preco_liquido': e.salePrice}).toList()
          };

          final response = await FutureProgressDialogWidget.show(context, AppApi.instance.postOrder(data)) as PostOrderResponse;

          if (response.status) {
            await OrderRepository.instance.updateId(order, response.id!);
            _order = order.copyWith(id: response.id!, synced: true, draft: false);
            await OrderRepository.instance.update(order);

            for (var item in items) {
              item = item.copyWith(orderId: response.id!);
              await OrderItemRepository.instance.update(item);
            }

            if (photoPath01 != '' && photoPath01 != null) {
              await AppApi.instance.sendImage(context, order.customerId.toString(), 'Anexo_pedido_${response.id}_1.jpg', photoPath01!);
            }

            if (photoPath02 != '' && photoPath02 != null) {
              await AppApi.instance.sendImage(context, order.customerId.toString(), 'Anexo_pedido_${response.id}_2.jpg', photoPath02!);
            }

            await AlertDialogWidget.show(
              context: context,
              title: '🗒️ Pedido',
              message: 'Pedido enviado com sucesso\n\nNúmero: ${_order!.id}',
              negativeActionLabel: '📤 Compartilhar',
              negativeAction: () async => await orderService.share(context, order, items, customer, companyUnit, priceList, paymentTerm),
              positiveActionLabel: '✅ OK',
              positiveAction: () => Navigator.pushNamedAndRemoveUntil(context, '/orders', ModalRoute.withName('/home')),
            );
          } else {
            await AlertDialogWidget.show(
              context: context,
              title: '🚫 Oops',
              message: '${response.message}.\n${response.details}\n\nVocê pode salvar o pedido e enviar depois.',
              negativeActionLabel: '❌ Fechar',
              negativeAction: () => Navigator.pop(context),
              positiveActionLabel: '✅ Salvar Rascunho',
              positiveAction: () => Navigator.pushNamedAndRemoveUntil(context, '/orders', ModalRoute.withName('/home')),
            );
          }
        } else {
          await AlertDialogWidget.show(
            context: context,
            title: '📝 Rascunho',
            message: 'Rascunho salvo com sucesso! Você pode alterá-lo e enviar mais tarde!',
            positiveActionLabel: '✅ OK',
            positiveAction: () => Navigator.pushNamedAndRemoveUntil(context, '/orders', ModalRoute.withName('/home')),
          );
        }
      }
    }
  }

  Future<bool> alertConfirm(BuildContext context) async {
    return await showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) {
        return AlertDialogWidget(
          title: '📷 Foto',
          message: 'Deseja remover esta foto?',
          positiveActionLabel: '✅ SIM',
          positiveAction: () => Navigator.pop(context, true),
          negativeActionLabel: '❌ NÃO',
          negativeAction: () => Navigator.pop(context, false),
        );
      },
    );
  }

  Future<void> notifyOrder(BuildContext context, String title, String message) async {
    AlertDialogWidget.show(context: context, title: title, message: message, positiveActionLabel: '✅ OK', positiveAction: () => Navigator.pop(context));
  }

  //Take Photo
  Future<void> takePhoto(BuildContext context) async {
    final photoPath = await Navigator.of(context).pushNamed<dynamic>('/take_photo');
    if (photoPath == null) return;

    if (!hasPhoto01) {
      photoPath01 = photoPath;
    } else {
      photoPath02 = photoPath;
    }
  }
}
