import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class OrderItemDialogController {
  late String _name;
  String get name => _name;

  late double _stock;
  double get stock => _stock;

  late double _tagPrice;
  double get tagPrice => _tagPrice;

  late int? _quantity;
  int get quantity => _quantity!;

  late double? _salePrice;
  double get salePrice => _salePrice!;
  set salePrice(double value) => _salePrice = value;

  late double? _discountPercentage;
  double get discountPercentage => _discountPercentage!;
  set discountPercentage(double value) => _discountPercentage = value;

  late double? _discountValue;
  double get discountValue => _discountValue!;
  set discountValue(double value) => _discountValue = value;

  double total = 0.0;

  late TextEditingController stockController;
  late TextEditingController quantityController;
  late TextEditingController salePriceController;
  late TextEditingController tagPriceController;
  late TextEditingController discountPercentageController;
  late TextEditingController discountValueController;
  late TextEditingController totalController;

  OrderItemDialogController(
    String name,
    double stock,
    double tagPrice,
    int? quantity,
    double? salePrice,
    double? discountPercentage,
    double? discountValue,
  ) {
    _name = name;
    _stock = stock;
    _tagPrice = tagPrice;
    _quantity = quantity ?? 0;
    _salePrice = salePrice ?? tagPrice;
    _discountPercentage = discountPercentage ?? 0;
    _discountValue = discountValue ?? 0;

    stockController = TextEditingController(text: formatTwoDigit(this.stock));
    quantityController = TextEditingController(text: this.quantity.toString());
    tagPriceController =
        TextEditingController(text: formatFourDigit(this.tagPrice));
    salePriceController =
        TextEditingController(text: formatFourDigit(this.salePrice));
    discountPercentageController =
        TextEditingController(text: formatTwoDigit(this.discountPercentage));
    discountValueController =
        TextEditingController(text: formatFourDigit(this.discountValue));
  }

  void quantityChanged(int quantity) {
    _quantity = quantity;
    updateTotal();
  }

  void salePriceChanged(String value) {
    salePrice = toDouble(value);
    if (salePrice > tagPrice) salePrice = tagPrice;

    discountValue = tagPrice - salePrice;
    if (discountValue < 0) {
      discountPercentage = 0;
      discountValue = 0;
    } else {
      discountPercentage = (discountValue / tagPrice) * 100;
    }

    updateValues();
  }

  void discountPercentageChanged(String value) {
    discountPercentage = toDouble(value);

    if (discountPercentage > 100) discountPercentage = 100;

    if (discountPercentage == 0) {
      salePrice = tagPrice;
      discountValue = 0;
    } else {
      discountValue = tagPrice * (discountPercentage / 100);
      salePrice = tagPrice - discountValue;
    }

    updateValues();
  }

  void discountValueChanged(String value) {
    discountValue = toDouble(value);

    if (discountValue > tagPrice) discountValue = tagPrice;

    if (discountValue == 0) {
      salePrice = tagPrice;
      discountPercentage = 0;
    } else {
      salePrice = tagPrice - discountValue;
      discountPercentage = (discountValue / tagPrice) * 100;
    }

    updateValues();
  }

  void updateValues() {
    salePriceController.text = formatFourDigit(salePrice);
    discountPercentageController.text = formatTwoDigit(discountPercentage);
    discountValueController.text = formatFourDigit(discountValue);
    updateTotal();
  }

  void updateTotal() {
    total = quantity == 0 ? 0.0 : salePrice * quantity;
  }

  double toDouble(String value) {
    value = value.replaceAll('.', '');
    value = value.replaceAll(',', '.');
    return double.parse(value);
  }

  String formatTwoDigit(dynamic value) {
    return NumberFormat.currency(locale: 'pt_BR', name: '', decimalDigits: 2)
        .format(value);
  }

  String formatFourDigit(dynamic value) {
    return NumberFormat.currency(locale: 'pt_BR', name: '', decimalDigits: 4)
        .format(value);
  }
}
