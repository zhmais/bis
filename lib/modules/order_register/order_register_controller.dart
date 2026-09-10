import 'package:bis/database/repositories/company_unit_repository.dart';
import 'package:bis/database/repositories/customer_repository.dart';
import 'package:bis/database/repositories/discounts_respository.dart';
import 'package:bis/database/repositories/order_item_repository.dart';
import 'package:bis/database/repositories/order_repository.dart';
import 'package:bis/database/repositories/payment_term_repository.dart';
import 'package:bis/database/repositories/price_list_repository.dart';
import 'package:bis/database/repositories/product_brand_repository.dart';
import 'package:bis/database/repositories/product_family_repository.dart';
import 'package:bis/database/repositories/product_repository.dart';
import 'package:bis/database/repositories/representatives_repository.dart';
import 'package:bis/extensions/numeric_text_editing_controller.dart';
import 'package:bis/modules/order_register/order_arguments.dart';
import 'package:bis/modules/order_type_search/order_type_search_arguments.dart';
import 'package:bis/modules/payment_term_search/payment_term_search_arguments.dart';
import 'package:bis/modules/sales/sales_arguments.dart';
import 'package:bis/shared/models/company_unit.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/models/discounts.dart';
import 'package:bis/shared/models/order.dart';
import 'package:bis/shared/models/order_item.dart';
import 'package:bis/shared/models/order_type.dart';
import 'package:bis/shared/models/payment_term.dart';
import 'package:bis/shared/models/price_list.dart';
import 'package:bis/shared/models/product.dart';
import 'package:bis/shared/models/representatives.dart';
import 'package:bis/shared/services/order_service.dart';
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/utils.dart';
import 'package:bis/shared/widgets/alert_dialog/alert_dialog_widget.dart';
import 'package:bis/shared/widgets/future_progress_dialog/future_progress_dialog_widget.dart';
import 'package:flutter/material.dart';
import 'package:bis/extensions/double_extensions.dart';

import '../financial/financial_arguments.dart';
import 'finish_order/finish_order_arguments.dart';

class OrderRegisterController {
  final OrderService orderService = OrderService();
  final OrderArguments arguments;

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

  OrderType? _orderType;
  OrderType get orderType => _orderType!;

  Representatives? _representative;
  Representatives get representative => _representative!;

  List<Discounts>? _discounts;
  List<Discounts> get discounts => _discounts!;

  PriceList? _priceList;
  PriceList get priceList => _priceList!;

  PaymentTerm? _paymentTerm;
  PaymentTerm get paymentTerm => _paymentTerm!;

  bool get applyPaymentTermDiscount => Settings.instance.paymentTermDiscountType == 'C';

  String get customerLabel {
    final fromCustomer = _customer?.displayName.trim() ?? '';
    if (fromCustomer.isNotEmpty) {
      return '${order.customerId} - $fromCustomer';
    }
    final stored = (order.customerFantasyName).trim();
    return '${order.customerId} - $stored';
  }

  String get companyUnitLabel =>
      '${order.companyUnitId} - ${order.companyUnitName ?? ''}';

  String get priceListLabel =>
      '${order.priceListCode ?? _priceList?.code ?? ''} - ${order.priceListName ?? _priceList?.name ?? ''}';

  String get representativeLabel =>
      '${_representative?.idRep ?? order.representativeId} - ${_representative?.name ?? ''}';

  String get paymentTermLabel =>
      '${order.paymentTermId} - ${order.paymentTermName}';

  String get noteLabel {
    final n = (order.note ?? '').trim();
    return n.isEmpty ? '-' : n;
  }

  String get noteInvoiceLabel {
    final n = (order.noteInvoice ?? '').trim();
    return n.isEmpty ? '-' : n;
  }

  late double discountPercentage;
  late double totalTagPrice;
  late double totalDiscount;
  late double total;
  late bool canEdit;
  bool loaded = false;

  OrderRegisterController(this.arguments) {
    _order = arguments.order;
    discountPercentage = arguments.discountPercentage ?? 0.0;
    total = arguments.total ?? 0.0;
    totalTagPrice = arguments.totalTagPrice ?? 0.0;
    totalDiscount = arguments.totalDiscount ?? 0.0;
    canEdit = arguments.canEdit ?? true;
  }

  Future<void> init() async {
    if (loaded) return;

    discountPercentageController = NumericTextEditingController(text: Utils.currencyFormatTwoDigit(discountPercentage, showSymbol: false));

    try {
      if (order.id != null) {
        _order = await OrderRepository.instance.findById(order.id!) ?? _order;
      }
      _discounts = await DiscountsRepository.instance.all();
      _items = await OrderItemRepository.instance.findByOrderId(order.id!);
      _companyUnit = await CompanyUnitRepository.instance.findById(order.companyUnitId);
      _customer = await CustomerRepository.instance.findByCustomerId(order.customerId);
      _orderType = OrderType.find(order.type.toString());
      _representative = await RepresentativesRepository.instance.findById(order.representativeId);
      final priceListCode = int.tryParse(order.priceListCode ?? '0') ?? 0;
      _priceList = await PriceListRepository.instance.findByPriceListId(order.companyUnitId, priceListCode);
      _paymentTerm = await PaymentTermRepository.instance.findByPaymentTermId(order.companyUnitId, order.paymentTermId);
      if (applyPaymentTermDiscount && _paymentTerm != null) {
        discountPercentage = _paymentTerm!.discountPercentage;
        discountPercentageController.text = Utils.decimalFormat(discountPercentage);
      }
    } catch (e, st) {
      debugPrint('OrderRegister init failed: $e\n$st');
      _items ??= [];
      _discounts ??= [];
      _orderType ??= OrderType.find(order.type.toString());
    }

    loaded = true;
  }

  Future<void> changePaymentTerm(BuildContext context) async {
    final selectedPaymentTerm = await Navigator.pushNamed(context, '/payment_term_search', arguments: PaymentTermSearchArguments(companyUnit: companyUnit, customer: customer, priceList: priceList, orderType: orderType)) as PaymentTerm?;
    if (selectedPaymentTerm == null) return;

    await FutureProgressDialogWidget.show(context, _paymentTermChanged(selectedPaymentTerm));
  }

  Future<void> changeTypeOrder(BuildContext context) async {
    final selectedOrderType = await Navigator.pushNamed(context, '/search_order_type', arguments: OrderTypeSearchArguments(companyUnit: companyUnit, customer: customer, type: 'T')) as OrderType?;
    if (selectedOrderType == null) return;

    await FutureProgressDialogWidget.show(context, _orderTypeChanged(selectedOrderType));
  }

  Future<void> changeRepresentative(BuildContext context) async {
    final selectedRepresentative = await Navigator.pushNamed(context, '/search_representative') as Representatives?;
    if (selectedRepresentative == null) return;

    await FutureProgressDialogWidget.show(context, _orderRepresentativeChanged(selectedRepresentative));
  }

  Future<void> _paymentTermChanged(PaymentTerm newPaymentTerm) async {
    _order = _order!.copyWith(paymentTermId: newPaymentTerm.paymentTermId, paymentTermName: newPaymentTerm.name, discountPercentage: paymentTerm.discountPercentage);
    await OrderRepository.instance.update(_order!);
    _paymentTerm = newPaymentTerm;

    if (applyPaymentTermDiscount) {
      discountPercentage = newPaymentTerm.discountPercentage;
      discountPercentageController.text = Utils.decimalFormat(discountPercentage);
      updateTotals();
    } else {
      for (var orderItem in items) {
        if (paymentTerm.discountPercentage == 0) {
          orderItem = orderItem.copyWith(discountValue: 0, salePrice: orderItem.tagPrice);
        } else {
          final discountValue = (orderItem.tagPrice * (paymentTerm.discountPercentage / 100)).roundDecimal(Settings.instance.currencyDecimals);
          final salePrice = orderItem.tagPrice - discountValue;
          orderItem = orderItem.copyWith(discountValue: discountValue, salePrice: salePrice);
        }

        await OrderItemRepository.instance.update(orderItem);
      }
    }

    await updateItems();
    updateTotals();
  }

  Future<void> _orderTypeChanged(OrderType newOrderType) async {
    _order = _order!.copyWith(type: newOrderType.value, typeName: newOrderType.label);
    await OrderRepository.instance.update(_order!);
    _orderType = newOrderType;
  }

  Future<void> _orderRepresentativeChanged(Representatives newRepresentative) async {
    _order = _order!.copyWith(representativeId: newRepresentative.idRep);
    await OrderRepository.instance.update(_order!);
    _representative = newRepresentative;
  }

  Future<void> addItem(BuildContext context) async {
    final brands = await ProductBrandRepository.instance.findByCompanyUnitId();
    final families = await ProductFamilyRepository.instance.findByCompanyUnitId();

    final arguments = {
      'orderId': order.id,
      'companyUnitId': companyUnit.id,
      'priceListId': priceList.priceListId,
      'totalOrder': orderService.totalItems(items),
      'orderDiscountPercentage': discountPercentage,
      'brands': brands,
      'families': families,
      'paymentTermDiscount': paymentTerm.discountPercentage,
      'grupoDescParc': customer.grupoDescParc,
    };

    final result = await Navigator.pushNamed(context, '/product_search', arguments: arguments) as Map<String, dynamic>?;

    if (result == null) {
      return;
    }

    final product = await ProductRepository.instance.findByProductIdAndPriceListId(
      order.companyUnitId,
      result['productId'],
      priceList.priceListId,
      customer.grupoDescParc!,
    );

    final orderItem = OrderItem(
      orderId: order.id!,
      productId: product!.productId,
      barCode: product.barCode,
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
    final product = await ProductRepository.instance.findByProductIdAndPriceListId(order.companyUnitId, item.productId, priceList.priceListId, customer.grupoDescParc!) as Product;

    final arguments = {
      'companyUnitId': product.companyUnitId,
      'productId': product.productId,
      'barCode': product.barCode,
      'name': product.name,
      'stock': product.stock,
      'tagPrice': product.tagPrice,
      'quantity': item.quantity,
      'salePrice': item.salePrice,
      'discountPercentage': ((item.discountValue / product.tagPrice) * 100).roundDecimal(2),
      'discountValue': item.discountValue,
      'maximumDiscountPercentage': product.maximumDiscountPercentage,
      'minimumPrice': product.minimumPrice,
      'totalOrder': orderService.totalItems(items),
      'orderDiscountPercentage': discountPercentage,
      'totalItemOrigin': item.salePrice * item.quantity,
      'paymentTermDiscount': paymentTerm.discountPercentage,
      'urlImage1': product.urlImage1,
    };

    final result = await Navigator.pushNamed(context, '/order_item', arguments: arguments) as Map<String, dynamic>?;

    if (result == null) return;

    item = item.copyWith(quantity: result['quantity'], discountValue: result['discountValue'], salePrice: result['salePrice']);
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
    if (order.synced) {
      Navigator.pop(context);
      return;
    }

    AlertDialogWidget.show(
      context: context,
      title: '🚫 Descartar Pedido',
      message: 'Confirma que deseja descartar o pedido?\n\nAs informações inseridas até aqui não serão salvas e o pedido será excluído da base de dados.',
      negativeActionLabel: '✅ Sim',
      negativeAction: () async {
        await OrderRepository.instance.delete(order);
        for (final item in items) await OrderItemRepository.instance.delete(item);
        Navigator.pushNamedAndRemoveUntil(context, '/orders', ModalRoute.withName('/home'));
      },
      positiveActionLabel: '❌ Não',
      positiveAction: () => Navigator.pushNamedAndRemoveUntil(context, '/orders', ModalRoute.withName('/home')),
    );
  }

  Future<void> finish(BuildContext context) async {
    if (items.isEmpty) {
      AlertDialogWidget.show(
        context: context,
        title: '❌ Oops',
        message: 'Adicione produtos ao pedido para prosseguir',
        positiveActionLabel: '✅ OK',
        positiveAction: () => Navigator.pop(context),
      );
      return;
    }

    _order = order.copyWith(
      discountValue: (orderService.totalItems(items) - total).roundDecimal(2),
      discountPercentage: discountPercentage.roundDecimal(2),
      itensCount: items.length,
      total: total,
    );
    await OrderRepository.instance.update(order);

    //Colocado para passar os argumetnos para página final
    FinishArguments arguments = new FinishArguments(orderId: order.id ?? 0, orderType: order.type ?? '');
    await Navigator.pushNamed(context, '/finish_order', arguments: arguments);

    // o pedido é recarregado para não perder a observação
    _order = await OrderRepository.instance.findById(order.id!);
  }

  void discountPercentageChanged(BuildContext context, String value) async {
    final dValue = Utils.parseDouble(value);
    final maximumDiscountPercentage = paymentTerm.maximumDiscountPercentage ?? 0;
    if (dValue > maximumDiscountPercentage) {
      await notifymaximumDiscountPercentageReached(context, 'O desconto máximo permitido para cond. de pagamento é de ${Utils.decimalFormat(paymentTerm.maximumDiscountPercentage)}%');
      discountPercentageController.text = Utils.decimalFormat(maximumDiscountPercentage);
      return;
    }

    discountPercentage = dValue;
    updateTotals();
  }

  void updateTotals() {
    updateTotalTagPrice();
    updateTotalDiscount();
    //updatePercentDiscount();
    updateTotal();

    //Grava o total do item e dos pedidos
    _order = order.copyWith(
      discountValue: (orderService.totalTagPrice(items) - total).roundDecimal(2),
      discountPercentage: discountPercentage.roundDecimal(2),
      itensCount: items.length,
      total: total,
    );

    OrderRepository.instance.update(order);
  }

  void updateTotal() => total = orderService.total(items, discountPercentage);

  void updateTotalTagPrice() => totalTagPrice = orderService.totalTagPrice(items);

  void updateTotalDiscount() => totalDiscount = orderService.totalDiscount(items, discountPercentage);

  //void updatePercentDiscount() => discountPercentage = orderService.totalDiscountPercent(items, discountPercentage);

  Future<void> share(BuildContext context, {String? shareType}) async => await orderService.share(context, order, items, customer, companyUnit, priceList, paymentTerm);

  Future<void> copy(BuildContext context) async => await orderService.copy(context, order, items);

  Future<void> sales(BuildContext context) async {
    //Get date now
    var date = new DateTime(DateTime.now().year, DateTime.now().month - 6, 1);
    final arguments = new SalesArguments(customer: order.customerId, dateInitial: date);

    Navigator.pushNamed(context, '/sales', arguments: arguments);
  }

  Future<void> financials(BuildContext context) async {
    final arguments = FinancialArguments(
      customer: order.customerId,
      representativeId: order.representativeId,
    );
    Navigator.pushNamed(context, '/financials', arguments: arguments);
  }

  Future<bool> notifymaximumDiscountPercentageReached(BuildContext context, String message) async {
    return await showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) {
        return AlertDialogWidget(
          title: '🚫 Desconto',
          message: message,
          positiveActionLabel: '✅ SIM',
          positiveAction: () => Navigator.pop(context, true),
        );
      },
    );
  }
}
