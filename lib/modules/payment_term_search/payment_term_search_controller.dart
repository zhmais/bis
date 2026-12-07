import 'package:bis/database/repositories/customer_payment_term_repository.dart';
import 'package:bis/shared/cache/cache_controller.dart';
import 'package:bis/database/repositories/order_item_repository.dart';
import 'package:bis/database/repositories/order_repository.dart';
import 'package:bis/database/repositories/payment_term_repository.dart';
import 'package:bis/database/repositories/product_repository.dart';
import 'package:bis/extensions/double_extensions.dart';
import 'package:bis/modules/order_register/order_arguments.dart';
import 'package:bis/modules/payment_term_search/payment_term_search_arguments.dart';
import 'package:bis/shared/models/company_unit.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/models/order.dart';
import 'package:bis/shared/models/order_item.dart';
import 'package:bis/shared/models/order_type.dart';
import 'package:bis/shared/models/payment_term.dart';
import 'package:bis/shared/models/price_list.dart';
import 'package:bis/shared/models/product.dart';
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

  void init(BuildContext context, PaymentTermSearchArguments arguments) {
    if (arguments.orderType!.value == 'B') {
      createAndOpenOrder(context, arguments.companyUnit!, arguments.customer!, arguments.priceList!, null, arguments.orderType!, arguments.items);
    } else if (arguments.onSelectPushToRoute == '/copy') {
      createAndOpenOrder(context, arguments.companyUnit!, arguments.customer!, arguments.priceList!, arguments.paymentTerm, arguments.orderType!, arguments.items);
    }
  }

  Future<void> query(int companyUnitId) async {
    await CacheController.instance.ensureOrderCatalog();
    final customerPaymentTerms = await CustomerPaymentTermRepository.instance.findByCustomerId(_customer.customerId!);
    final List<int> permittedIds = customerPaymentTerms.isEmpty ? [] : customerPaymentTerms.map((e) => e.paymentTermId).toList();

    final query = queryController.text;
    if (permittedIds.isEmpty) {
      _paymentTerms = await PaymentTermRepository.instance.query(
        companyUnitId: companyUnitId,
        grupoCondicao: _customer.grupoCondicao!,
        paymentTermId: int.tryParse(query),
        name: query,
      );
    } else {
      _paymentTerms = await PaymentTermRepository.instance.queryPermitted(
        companyUnitId: companyUnitId,
        grupoCondicao: _customer.grupoCondicao!,
        permittedIds: permittedIds,
        paymentTermId: int.tryParse(query),
        name: query,
      );
    }
  }

  Future<void> select(BuildContext context, PaymentTerm select, {String? route, CompanyUnit? companyUnit, Customer? customer, PriceList? priceList, OrderType? orderType, List<OrderItem>? items}) async {
    switch (route) {
      case '/order':
        createAndOpenOrder(context, companyUnit!, customer!, priceList!, select, orderType!, items);
        break;
      default:
        Navigator.pop(context, select);
        break;
    }
  }

  void createAndOpenOrder(BuildContext context, CompanyUnit companyUnit, Customer customer, PriceList priceList, PaymentTerm? paymentTerm, OrderType orderType, List<OrderItem>? items) async {
    var order = Order(
      companyUnitId: companyUnit.id,
      companyUnitName: companyUnit.fantasyName,
      representativeId: Settings.instance.representativeId!,
      representativeOrderId: Settings.instance.representativeId!,
      customerId: customer.customerId!,
      customerFantasyName: customer.displayName,
      userId: Settings.instance.representativeId!,
      priceListId: priceList.priceListId,
      priceListCode: priceList.code.toString(),
      priceListName: priceList.name,
      paymentTermId: paymentTerm != null ? paymentTerm.paymentTermId : 0,
      paymentTermName: paymentTerm != null ? paymentTerm.name : '',
      discountValue: 0.0,
      discountPercentage: 0.0,
      discountGeneralPercentage: 0.0,
      discountGeneralValue: 0.0,
      itensCount: 0,
      total: 0.0,
      type: orderType.value,
      typeName: orderType.label,
      draft: true,
      synced: false,
      dateCreated: DateTime.now(),
    );
    final orderId = await OrderRepository.instance.insert(order);
    order = order.copyWith(id: orderId);

    //Grava items (clone) e abre o pedido editável — não joga só na lista.
    if (items != null) {
      final totalOrder = await createItemsOrder(context, customer, priceList, paymentTerm, order, items);
      final createdItems = await OrderItemRepository.instance.findByOrderId(orderId);
      final tagTotal = createdItems.fold<double>(
        0.0,
        (sum, e) => sum + (e.tagPrice * e.quantity),
      );
      final discountTotal = createdItems.fold<double>(
        0.0,
        (sum, e) => sum + (e.discountValue * e.quantity),
      );
      final payDiscount = paymentTerm?.discountPercentage ?? 0.0;

      order = order.copyWith(
        total: totalOrder,
        itensCount: createdItems.length,
        draft: true,
        synced: false,
        discountPercentage: payDiscount,
        discountValue: discountTotal,
      );
      await OrderRepository.instance.update(order);

      if (!context.mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/order',
        ModalRoute.withName('/orders'),
        arguments: OrderArguments(
          order: order,
          canEdit: true,
          total: totalOrder,
          totalTagPrice: tagTotal,
          totalDiscount: discountTotal,
          discountPercentage: payDiscount,
        ),
      );
    } else {
      if (!context.mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/order',
        ModalRoute.withName('/orders'),
        arguments: OrderArguments(order: order, canEdit: true),
      );
    }
  }

  Future<double> createItemsOrder(BuildContext context, Customer customer, PriceList priceList, PaymentTerm? paymentTerm, Order order, List<OrderItem> items) async {
    //Percorre lista de produtos para copiar o pedido
    double total = 0;

    for (var e in items) {
      //Busca produto na tabela atual
      Product? product = await ProductRepository.instance.findByProductIdAndPriceListId(order.companyUnitId, e.productId, priceList.priceListId, customer.grupoDescParc!);

      if (product != null) {
        double salePrice = 0;
        double discountValue = 0;

        //Calcula valores
        if (paymentTerm == null || paymentTerm.discountPercentage == 0) {
          salePrice = product.tagPrice;
        } else {
          discountValue = (product.tagPrice * (paymentTerm.discountPercentage / 100)).roundDecimal(Settings.instance.currencyDecimals);
          salePrice = product.tagPrice - discountValue;
        }

        total += (salePrice * e.quantity);

        //Cria o modelo
        OrderItem orderItem = OrderItem(
          orderId: order.id!,
          productId: product.productId,
          barCode: product.barCode,
          productName: product.name,
          brandName: product.brandName,
          familyName: product.familyName,
          quantity: e.quantity,
          tagPrice: product.tagPrice,
          discountValue: discountValue,
          salePrice: salePrice,
        );

        //Adiciona item
        await OrderItemRepository.instance.insert(orderItem);
      }
    }

    //Abre a consulta de orders
    return total;
  }
}
