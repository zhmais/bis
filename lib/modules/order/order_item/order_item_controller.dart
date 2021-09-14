import 'package:bis/extensions/numeric_text_editing_controller.dart';
import 'package:bis/shared/utils.dart';
import 'package:flutter/material.dart';
import 'package:bis/extensions/double_extensions.dart';

class OrderItemController {
  final formKey = GlobalKey<FormState>();

  late String _name;
  String get name => _name;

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

  late double? _discountValue;
  double get discountValue => _discountValue!;
  set discountValue(double value) => _discountValue = value;

  double get totalOrder {
    var value = (_totalOrder + total) - _totalItemOrigin;
    return _orderDiscountPercentage == 0
        ? value
        : value - ((value * _orderDiscountPercentage) / 100);
  }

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

  OrderItemController(Map<String, dynamic> arguments) {
    _name = arguments['name'];
    _stock = arguments['stock'] as double;
    _tagPrice = arguments['tagPrice'] as double;
    _quantity = arguments['quantity'] as double? ?? 0.0;
    _salePrice = arguments['salePrice'] as double? ?? tagPrice;
    _discountPercentage = arguments['discountPercentage'] as double? ?? 0;
    _discountValue = arguments['discountValue'] as double? ?? 0;
    _totalOrder = arguments['totalOrder'] as double? ?? 0.0;
    _orderDiscountPercentage =
        arguments['orderDiscountPercentage'] as double? ?? 0.0;
    _totalItemOrigin = arguments['totalItemOrigin'] as double? ?? 0.0;

    stockController = NumericTextEditingController(
        text: Utils.decimalFormat(this.stock, decimals: 3));
    quantityController = NumericTextEditingController(
        text: Utils.decimalFormat(this.quantity, decimals: 3));
    tagPriceController = NumericTextEditingController(
        text: Utils.currencyFormatFourDigit(this.tagPrice, showSymbol: false));
    salePriceController = NumericTextEditingController(
        text: Utils.currencyFormatFourDigit(this.salePrice, showSymbol: false));
    discountPercentageController = NumericTextEditingController(
        text: Utils.currencyFormatTwoDigit(this.discountPercentage,
            showSymbol: false));
    discountValueController = NumericTextEditingController(
        text: Utils.currencyFormatFourDigit(this.discountValue,
            showSymbol: false));
  }

  String? quantityValidator(String? value) {
    if (value?.isEmpty ?? true) return 'Informe a quantidade';
    if (Utils.toDouble(value!) == 0) return 'Deve ser maior que zero';
    return null;
  }

  String? salePriceValidator(String? value) {
    if (value?.isEmpty ?? true) return 'Informe o preço de venda';
    if (Utils.toDouble(value!) == 0) return 'Deve ser maior que zero';
    return null;
  }

  String? discountPercentageValidator(String? value) =>
      value?.isEmpty ?? true ? 'Deve ser preenchido' : null;

  String? discountValueValidator(String? value) =>
      value?.isEmpty ?? true ? 'Informe o valor de desconto' : null;

  void quantityChanged(String value) {
    quantity = Utils.toDouble(value);
    updateValues();
  }

  void salePriceChanged(String value) {
    salePrice = Utils.toDouble(value);
    if (salePrice > tagPrice) salePrice = tagPrice;

    discountValue = (tagPrice - salePrice).roundDecimal(4);
    if (discountValue < 0) {
      discountPercentage = 0;
      discountValue = 0;
    } else {
      discountPercentage = ((discountValue / tagPrice) * 100).roundDecimal(2);
    }

    updateValues();
  }

  void discountPercentageChanged(String value) {
    discountPercentage = Utils.toDouble(value);

    if (discountPercentage > 100) discountPercentage = 100;

    if (discountPercentage == 0) {
      salePrice = tagPrice;
      discountValue = 0;
    } else {
      discountValue = (tagPrice * (discountPercentage / 100)).roundDecimal(4);
      salePrice = (tagPrice - discountValue).roundDecimal(4);
    }

    updateValues();
  }

  void discountValueChanged(String value) {
    discountValue = Utils.toDouble(value);

    if (discountValue > tagPrice) discountValue = tagPrice;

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
    quantityController.text = Utils.decimalFormat(quantity, decimals: 3);
    salePriceController.text =
        Utils.currencyFormatFourDigit(salePrice, showSymbol: false);
    discountPercentageController.text =
        Utils.currencyFormatTwoDigit(discountPercentage, showSymbol: false);
    discountValueController.text =
        Utils.currencyFormatFourDigit(discountValue, showSymbol: false);
    updateTotal();
  }

  void updateTotal() {
    total = quantity == 0 ? 0.0 : (salePrice * quantity).roundDecimal(4);
  }

  void confirmItem(BuildContext context) {
    if (!formKey.currentState!.validate()) return;

    Map<String, dynamic> result = {
      'quantity': quantity,
      'discountValue': discountValue,
      'salePrice': salePrice
    };

    Navigator.pop(context, result);
  }
}
