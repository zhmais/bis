import 'package:universal_io/io.dart';

import 'package:bis/apis/app/app_api.dart';
import 'package:bis/apis/app/methods/post_order.dart';
import 'package:bis/database/repositories/company_unit_repository.dart';
import 'package:bis/database/repositories/customer_repository.dart';
import 'package:bis/database/repositories/discounts_respository.dart';
import 'package:bis/database/repositories/order_item_repository.dart';
import 'package:bis/database/repositories/order_repository.dart';
import 'package:bis/database/repositories/payment_term_repository.dart';
import 'package:bis/database/repositories/price_list_repository.dart';
import 'package:bis/extensions/numeric_text_editing_controller.dart';
import 'package:bis/shared/models/company_unit.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/models/discounts.dart';
import 'package:bis/shared/models/order.dart';
import 'package:bis/shared/models/order_item.dart';
import 'package:bis/shared/models/order_type.dart';
import 'package:bis/shared/models/payment_term.dart';
import 'package:bis/shared/models/price_list.dart';
import 'package:bis/shared/services/order_service.dart';
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/utils.dart';
import 'package:bis/shared/utils/form_scroll.dart';
import 'package:bis/shared/utils/user_facing_error.dart';
import 'package:bis/shared/widgets/alert_dialog/alert_dialog_widget.dart';
import 'package:bis/shared/widgets/future_progress_dialog/future_progress_dialog_widget.dart';
import 'package:flutter/material.dart';
import 'package:bis/extensions/double_extensions.dart';
import 'package:intl/intl.dart';

class FinishOrderController {
  final formKey = GlobalKey<FormState>();
  final noteFieldKey = GlobalKey();
  final noteFocusNode = FocusNode();
  late TextEditingController noteController;
  late TextEditingController noteInvoiceController;
  late NumericTextEditingController customerOrderIdController;
  late NumericTextEditingController discountPercentageController;
  final OrderService orderService = OrderService();

  late double totalTagPrice = 0;
  late double totalDiscount = 0;
  late double discountPercentage = 0;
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

  List<Discounts>? _discounts;
  List<Discounts> get discounts => _discounts!;

  bool get applyPaymentTermDiscount => _discounts!.length > 0;

  Future<void> init(int orderId) async {
    _order = await OrderRepository.instance.findById(orderId) as Order;
    _items = await OrderItemRepository.instance.findByOrderId(orderId);

    _companyUnit = await CompanyUnitRepository.instance.findById(order.companyUnitId);
    _orderType = OrderType.find(_order!.type ?? '');
    _customer = await CustomerRepository.instance.findByCustomerId(order.customerId);
    _priceList = await PriceListRepository.instance.findByPriceListId(order.companyUnitId, int.parse(order.priceListCode ?? '0'));
    _paymentTerm = await PaymentTermRepository.instance.findByPaymentTermId(order.companyUnitId, order.paymentTermId);
    _discounts = await DiscountsRepository.instance.all();

    noteController = TextEditingController(text: order.note ?? '');
    noteInvoiceController = TextEditingController(text: order.noteInvoice ?? '');
    customerOrderIdController = NumericTextEditingController(text: order.customerOrderId ?? '');
    discountPercentageController = NumericTextEditingController(text: Utils.decimalFormat(order.discountGeneralPercentage, decimals: 1));
    discountPercentage = applyPaymentTermDiscount ? order.discountGeneralPercentage : 0.0;

    //Get photos
    photoPath01 = photoPath01 ?? _order!.photo01;
    photoPath02 = photoPath02 ?? _order!.photo02;

    totalTagPrice = sumTagPrice;
    totalDiscount = (sumTagPrice - sumSalePrice) + order.discountGeneralValue;
    total = totalTagPrice - totalDiscount;
  }

  String? noteValidator(String? value) => Settings.instance.orderNoteRequired
      ? value?.isEmpty ?? true
          ? 'Por favor, informe observação sobre o pedido'
          : null
      : null;

  double get sumTagPrice => items.fold(0.0, (double previousValue, element) => previousValue + (element.tagPrice * element.quantity).roundDecimal(4));
  double get sumSalePrice => items.fold(0.0, (double previousValue, element) => previousValue + (element.salePrice * element.quantity).roundDecimal(4));

  //double get total => (sumItems - order.discountValue).roundDecimal(2);

  //Atualiza o retorno
  Future<void> onWillPop() async {
    _order = order.copyWith(note: noteController.text);
    await OrderRepository.instance.update(order);
    updateTotals();
  }

  //Salva e envia
  Future<void> saveAndSend(BuildContext context, bool send, bool finish) async {
    if (finish == true) {
      final valid = await validateFormAndReveal(
        formKey,
        preferred: [
          FormScrollTarget(
            key: noteFieldKey,
            focusNode: noteFocusNode,
            hasError: () => noteValidator(noteController.text) != null,
          ),
        ],
      );
      if (!valid) return;

      if (send == true && order.type == 'V' && Settings.instance.hasOrderMinimunValue && (total < Settings.instance.orderMinimunValue)) {
        await notifyOrder(context, '💰 Valor mínimo', 'Para enviar o pedido, por gentileza realize o valor mínimo de ${Utils.currencyFormatTwoDigit(Settings.instance.orderMinimunValue)}');
        return;
      }

      if (_discounts!.length > 0 && order.discountGeneralPercentage > 0) {
        bool error = false;
        double orderTotal = (order.total + order.discountGeneralValue);
        List<Discounts>? list = _discounts?.where((e) => orderTotal >= e.minValue! && (orderTotal <= e.maxValue! || e.maxValue == null)).toList();

        if (list!.length > 0) {
          list = list.where((e) => e.percDesc! >= order.discountGeneralPercentage).toList();
          if (list.length == 0) {
            error = true;
          }
        } else {
          error = true;
        }

        if (error == true) {
          await notifyOrder(context, '🚫 Desconto', 'Não encontramos nenhuma faixa de desconto disponível para o valor do pedido%');
          return;
        }
      }
    }

    //Atualiza os dados
    _order = order.copyWith(
      priceListCode: _priceList!.code.toString(),
      priceListName: _priceList!.name,
      companyUnitName: _companyUnit!.fantasyName,
      typeName: _orderType!.label,
      note: noteController.text,
      noteInvoice: noteInvoiceController.text,
      customerOrderId: customerOrderIdController.text,
      dateCreated: DateTime.now(),
      photo01: photoPath01,
      photo02: photoPath02,
    );
    await OrderRepository.instance.update(order);

    //Atualiza os totais
    updateTotals();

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
          final data = await _buildPostOrderPayload();

          final response = await FutureProgressDialogWidget.show(context, AppApi.instance.postOrder(data)) as PostOrderResponse;

          if (response.status) {
            final serverId = response.id;
            if (serverId == null) {
              await AlertDialogWidget.show(
                context: context,
                title: '🚫 Oops',
                message: '${UserFacingError.orderSendFailed}\n\nVocê pode salvar o pedido e enviar depois.',
                negativeActionLabel: '❌ Fechar',
                negativeAction: () => Navigator.pop(context),
                positiveActionLabel: '✅ Salvar Rascunho',
                positiveAction: () => Navigator.pushNamedAndRemoveUntil(context, '/orders', ModalRoute.withName('/home')),
              );
              return;
            }

            try {
              await OrderRepository.instance.updateId(order, serverId);
              _order = order.copyWith(id: serverId, synced: true, draft: false);
              await OrderRepository.instance.update(order);
              _items = items.map((e) => e.copyWith(orderId: serverId)).toList();
            } catch (e) {
              final errorMessage = UserFacingError.message(
                e,
                fallback: UserFacingError.orderSendFailed,
              );
              await AlertDialogWidget.show(
                context: context,
                title: '🚫 Oops',
                message: '$errorMessage\n\nO pedido pode ter sido aceito no servidor. Verifique em Pedidos antes de reenviar.',
                negativeActionLabel: '❌ Fechar',
                negativeAction: () => Navigator.pop(context),
                positiveActionLabel: '✅ Ir para Pedidos',
                positiveAction: () => Navigator.pushNamedAndRemoveUntil(context, '/orders', ModalRoute.withName('/home')),
              );
              return;
            }

            if (photoPath01 != '' && photoPath01 != null) {
              await AppApi.instance.sendImage(context, serverId.toString(), 'P', 'Anexo_pedido_${serverId}_1.jpg', photoPath01!);
            }

            if (photoPath02 != '' && photoPath02 != null) {
              await AppApi.instance.sendImage(context, serverId.toString(), 'P', 'Anexo_pedido_${serverId}_2.jpg', photoPath02!);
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
            final errorMessage = UserFacingError.combine(
              message: response.message,
              details: response.details,
              fallback: UserFacingError.orderSendFailed,
            );
            await AlertDialogWidget.show(
              context: context,
              title: '🚫 Oops',
              message: '$errorMessage\n\nVocê pode salvar o pedido e enviar depois.',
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

  //Alerta de confirmação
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

  /// Monta o JSON do POST. Bonificação (B) não usa condição 0 no ERP (estoura 500)
  /// e os itens vão com líquido zerado.
  Future<Map<String, dynamic>> _buildPostOrderPayload() async {
    final isBonus = (order.type ?? '').toUpperCase() == 'B';
    final condPagto = await _resolvePaymentTermIdForPost(isBonus: isBonus);

    return {
      'id_empresa': order.companyUnitId,
      'id_cliente': order.customerId,
      'id_rep': order.representativeId,
      'id_pedido_cli': order.customerOrderId?.replaceAll('.', ''),
      'id_usuario': order.representativeId,
      'id_cond_pagto': condPagto,
      'perc_desc': isBonus ? 0.0 : order.discountPercentage,
      'preco_desc': isBonus ? 0.0 : order.discountValue,
      'perc_desc_geral': isBonus ? 0.0 : order.discountGeneralPercentage,
      'preco_desc_geral': isBonus ? 0.0 : order.discountGeneralValue,
      'observacao': order.note,
      'observacao_nf': order.noteInvoice,
      'dt_pedido': DateFormat('dd-MM-yyyy HH:mm:ss').format(order.dateCreated!),
      'tipo_movimento': order.type,
      'itens': items.map((e) {
        final tag = e.tagPrice;
        if (isBonus) {
          return {
            'id_produto': e.productId,
            'quant': e.quantity,
            'preco_tabela': tag,
            'preco_desc': tag,
            'preco_liquido': 0.0,
          };
        }
        return {
          'id_produto': e.productId,
          'quant': e.quantity,
          'preco_tabela': tag,
          'preco_desc': e.discountValue,
          'preco_liquido': e.salePrice,
        };
      }).toList(),
    };
  }

  /// Bonificação é criada com `paymentTermId = 0` (só UI). O painel costuma
  /// quebrar com FK/find em condição 0 — usa uma condição real do cliente/empresa.
  Future<int> _resolvePaymentTermIdForPost({required bool isBonus}) async {
    if (!isBonus || order.paymentTermId != 0) {
      return order.paymentTermId;
    }

    final grupo = (customer.grupoCondicao ?? '').trim();
    if (grupo.isNotEmpty) {
      final terms = await PaymentTermRepository.instance.query(
        companyUnitId: order.companyUnitId,
        grupoCondicao: grupo,
      );
      if (terms.isNotEmpty) {
        return terms.first.paymentTermId;
      }
    }

    final all = await PaymentTermRepository.instance.all();
    final forUnit = all.where((t) => t.companyUnitId == order.companyUnitId).toList();
    if (forUnit.isNotEmpty) {
      return forUnit.first.paymentTermId;
    }
    if (all.isNotEmpty) {
      return all.first.paymentTermId;
    }

    return 0;
  }

  //Notificação
  Future<void> notifyOrder(BuildContext context, String title, String message) async {
    await AlertDialogWidget.show(
      context: context,
      title: title,
      message: message,
      positiveActionLabel: '✅ OK',
      positiveAction: () => Navigator.of(context, rootNavigator: true).pop(),
    );
  }

  //Atualiza o valor de desconos
  void discountPercentageChanged(BuildContext context, String value) async {
    double dValue = Utils.parseDouble(value);
    double maximumDiscountPercentage = 0;

    if (dValue > 100) {
      notifyOrder(context, '🚫 Desconto', 'Não é possível informar faixa de desconto superior a 100%');
      dValue = 0;
      discountPercentage = 0;
    } else if (dValue <= 0) {
      dValue = 0;
      discountPercentage = 0;
    } else if (_discounts!.length > 0) {
      double orderTotal = sumSalePrice;
      List<Discounts>? list = _discounts?.where((e) => orderTotal >= e.minValue! && (orderTotal <= e.maxValue! || e.maxValue == null)).toList();

      if (list!.length > 0) {
        list = list.where((e) => e.percDesc! >= dValue).toList();
        maximumDiscountPercentage = list.length > 0 ? (list[0].percDesc ?? 0) : 0;
      } else {
        maximumDiscountPercentage = 0;
      }

      if (dValue > maximumDiscountPercentage) {
        notifyOrder(context, '🚫 Desconto', 'Não encontramos nenhuma faixa de desconto disponível para o valor do pedido%');
        discountPercentageController.text = Utils.decimalFormat(maximumDiscountPercentage, decimals: 1);
        dValue = maximumDiscountPercentage;
      }

      discountPercentage = dValue;
    }

    updateTotals();
  }

  //Atualiza os totais
  void updateTotals() {
    final totalDesc = sumSalePrice * discountPercentage / 100;

    //Grava o total do item e dos pedidos
    _order = order.copyWith(
      discountGeneralValue: (totalDesc).roundDecimal(2),
      discountGeneralPercentage: discountPercentage.roundDecimal(2),
      total: total,
    );

    OrderRepository.instance.update(order);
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
