import 'dart:async';

import 'package:bis/database/repositories/product_stock_repository.dart';
import 'package:bis/shared/cache/cache_controller.dart';
import 'package:bis/extensions/numeric_text_editing_controller.dart';
import 'package:bis/shared/models/product_stock.dart';
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/utils.dart';
import 'package:bis/shared/utils/form_scroll.dart';
import 'package:bis/shared/widgets/alert_dialog/alert_dialog_widget.dart';
import 'package:flutter/material.dart';
import 'package:bis/extensions/double_extensions.dart';
//import 'package:pdf/widgets.dart';

class OrderItemController {
  final formKey = GlobalKey<FormState>();

  late String _productId;
  String get productId => _productId;

  late String _name;
  String get name => _name;

  late String _barCode;
  String get barCode => _barCode;

  late double _stock;
  double get stock => _stock;

  late double _tagPrice;
  double get tagPrice => _tagPrice;

  late double? _quantity;
  double get quantity => _quantity!;
  set quantity(double value) => _quantity = value;

  late double? _salePrice;
  double get salePrice => _salePrice!;
  set salePrice(double value) => _salePrice = value;

  late double? _discountPercentage;
  double get discountPercentage => _discountPercentage!;
  set discountPercentage(double value) => _discountPercentage = value;

  late double _maximumDiscountPercentage;
  double get maximumDiscountPercentage => _maximumDiscountPercentage;
  bool get isDiscountAllowed => maximumDiscountPercentage > 0.0;

  late double? _minimumPrice;
  double get minimumPrice => _minimumPrice!;
  set minimumPrice(double value) => _minimumPrice = value;

  late double? _discountValue;
  double get discountValue => _discountValue!;
  set discountValue(double value) => _discountValue = value;

  bool get applyPaymentTermDiscount => Settings.instance.paymentTermDiscountType == 'I';

  double get totalOrder {
    var value = (_totalOrder + total) - _totalItemOrigin;
    return _orderDiscountPercentage == 0 ? value : value - ((value * _orderDiscountPercentage) / 100);
  }

  late String _urlImage1;
  String get urlImage1 => _urlImage1;

  double total = 0.0;
  late double _totalOrder;
  late double _orderDiscountPercentage;
  late double _totalItemOrigin;

  late NumericTextEditingController stockController;
  late NumericTextEditingController quantityController;
  late NumericTextEditingController tagPriceController;
  late NumericTextEditingController salePriceController;
  late NumericTextEditingController discountPercentageController;
  late NumericTextEditingController discountValueController;
  late TextEditingController totalController;
  late List<ProductStock> productStock;

  Future<void> query(String productId) async {
    await CacheController.instance.ensureProductStock();
    productStock = await ProductStockRepository.instance.query(productId);
  }

  OrderItemController(Map<String, dynamic> arguments) {
    _productId = arguments['productId'].toString();
    _name = arguments['name'];
    _barCode = arguments['barCode'];
    _stock = arguments['stock'] as double;
    _tagPrice = arguments['tagPrice'] as double;
    _quantity = arguments['quantity'] as double? ?? 0.0;
    _salePrice = arguments['salePrice'] as double? ?? tagPrice;
    _discountPercentage = arguments['discountPercentage'] as double? ?? 0;
    _maximumDiscountPercentage = arguments['maximumDiscountPercentage'] as double? ?? 0;
    //_minimumPrice = arguments['minimumPrice'] as double? ?? tagPrice;
    _discountValue = arguments['discountValue'] as double? ?? 0;
    _totalOrder = arguments['totalOrder'] as double? ?? 0.0;
    _orderDiscountPercentage = arguments['orderDiscountPercentage'] as double? ?? 0.0;
    _totalItemOrigin = arguments['totalItemOrigin'] as double? ?? 0.0;
    _urlImage1 = arguments['urlImage1'] ?? '';

    //Aplica desconto cond pagto
    if (applyPaymentTermDiscount) {
      double paymentTermDiscount = arguments['paymentTermDiscount'];
      if (paymentTermDiscount != 0) {
        discountPercentage = paymentTermDiscount;
        discountValue = (tagPrice * (discountPercentage / 100)).roundDecimal(Settings.instance.currencyDecimals);
        salePrice = tagPrice - discountValue;
      }
    }

    //Aplica preço minimo correto
    minimumPrice = salePrice;
    if (maximumDiscountPercentage > 0){
      minimumPrice = minimumPrice - (minimumPrice * maximumDiscountPercentage / 100).roundDecimal(Settings.instance.currencyDecimals);
    }

    stockController = NumericTextEditingController(text: Utils.decimalFormat(this.stock, decimals: Settings.instance.quantityDecimals));
    quantityController = NumericTextEditingController(text: Utils.decimalFormat(this.quantity, decimals: Settings.instance.quantityDecimals));
    tagPriceController = NumericTextEditingController(text: Utils.currencyFormatFourDigit(this.tagPrice, showSymbol: false, decimalDigits: Settings.instance.currencyDecimals));
    salePriceController = NumericTextEditingController(text: Utils.currencyFormatFourDigit(this.salePrice, showSymbol: false, decimalDigits: Settings.instance.currencyDecimals));
    discountPercentageController = NumericTextEditingController(text: Utils.currencyFormatTwoDigit(this.discountPercentage, showSymbol: false));
    discountValueController = NumericTextEditingController(text: Utils.currencyFormatFourDigit(this.discountValue, showSymbol: false, decimalDigits: Settings.instance.currencyDecimals));
  }

  String? quantityValidator(String? value) {
    if (value?.isEmpty ?? true) return 'Informe a quantidade';
    if (Utils.parseDouble(value!) == 0) return 'Deve ser maior que zero';
    return null;
  }

  String? salePriceValidator(String? value) {
    if (value?.isEmpty ?? true) return 'Informe o preço de venda';
    if (Utils.parseDouble(value!) == 0) return 'Deve ser maior que zero';
    return null;
  }

  String? discountPercentageValidator(String? value) => value?.isEmpty ?? true ? 'Deve ser preenchido' : null;

  String? discountValueValidator(String? value) => value?.isEmpty ?? true ? 'Informe o valor de desconto' : null;

  void quantityChanged(String value) {
    quantity = Utils.parseDouble(value);
    updateValues();
  }

  void salePriceChanged(BuildContext context, String value) async {
    double newSalePrice = Utils.parseDouble(value).roundDecimal(Settings.instance.currencyDecimals);
    if (newSalePrice < minimumPrice) {
      await notifyInvalidCondition(context, 'O preço de venda mínimo é ${Utils.currencyFormat(minimumPrice)}');
      salePriceController.text = Utils.currencyFormat(salePrice, showSymbol: false);
      return;
    }

    salePrice = newSalePrice;
    discountValue = (tagPrice - salePrice).roundDecimal(Settings.instance.currencyDecimals);
    if (discountValue < 0) {
      discountPercentage = 0;
      discountValue = 0;
    } else {
      discountPercentage = ((discountValue / tagPrice) * 100).roundDecimal(2);
    }

    updateValues();
  }

  void discountPercentageChanged(BuildContext context, String value) async {
    double newDiscountPercentage = Utils.parseDouble(value).roundDecimal(2);
    if (newDiscountPercentage > maximumDiscountPercentage) {
      await notifyInvalidCondition(context, 'A porcentagem de desconto máxima é ${Utils.decimalFormat(maximumDiscountPercentage)}%');
      discountPercentageController.text = Utils.decimalFormat(discountPercentage);
      return;
    }

    discountPercentage = newDiscountPercentage;
    if (discountPercentage == 0) {
      salePrice = tagPrice;
      discountValue = 0;
    } else {
      discountValue = (tagPrice * (discountPercentage / 100)).roundDecimal(Settings.instance.currencyDecimals);
      salePrice = (tagPrice - discountValue).roundDecimal(Settings.instance.currencyDecimals);
    }

    updateValues();
  }

  void discountValueChanged(BuildContext context, String value) async {
    final newDiscountValue = Utils.parseDouble(value).roundDecimal(Settings.instance.currencyDecimals);
    final discountValueMax = (tagPrice - minimumPrice).roundDecimal(Settings.instance.currencyDecimals);
    if (newDiscountValue > discountValueMax) {
      await notifyInvalidCondition(context, 'O valor máximo de desconto é ${Utils.currencyFormat(discountValueMax)}');
      discountValueController.text = Utils.currencyFormat(discountValue, showSymbol: false);
      return;
    }

    discountValue = newDiscountValue;
    if (discountValue == 0) {
      salePrice = tagPrice;
      discountPercentage = 0;
    } else {
      salePrice = (tagPrice - discountValue).roundDecimal(4);
      discountPercentage = ((discountValue / tagPrice) * 100).roundDecimal(2);
    }

    updateValues();
  }

  void updateValues() {
    quantityController.text = Utils.decimalFormat(quantity, decimals: Settings.instance.quantityDecimals);
    salePriceController.text = Utils.currencyFormatFourDigit(salePrice, showSymbol: false, decimalDigits: Settings.instance.currencyDecimals);
    discountPercentageController.text = Utils.currencyFormatTwoDigit(discountPercentage, showSymbol: false);
    discountValueController.text = Utils.currencyFormatFourDigit(discountValue, showSymbol: false, decimalDigits: Settings.instance.currencyDecimals);
    updateTotal();
  }

  void updateTotal() {
    total = quantity == 0 ? 0.0 : (salePrice * quantity).roundDecimal(4);
  }

  Future<void> confirmItem(BuildContext context) async {
    // Commit valores ainda no TextField (sem Enter/Tab/blur) antes de validar/enviar.
    quantity = Utils.parseDouble(quantityController.text);
    salePrice = Utils.parseDouble(salePriceController.text).roundDecimal(Settings.instance.currencyDecimals);
    discountValue = Utils.parseDouble(discountValueController.text).roundDecimal(Settings.instance.currencyDecimals);
    discountPercentage = Utils.parseDouble(discountPercentageController.text).roundDecimal(2);
    updateTotal();

    final valid = await validateFormAndReveal(formKey);
    if (!valid) return;

    Map<String, dynamic> result = {'quantity': quantity, 'discountValue': discountValue, 'salePrice': salePrice};

    Navigator.pop(context, result);
  }

  Future<void> notifyInvalidCondition(BuildContext context, String message) async {
    await AlertDialogWidget.show(context: context, title: '🚫 Condição não permitida', message: message, positiveActionLabel: '✅ OK', positiveAction: () => Navigator.pop(context));
  }
}
