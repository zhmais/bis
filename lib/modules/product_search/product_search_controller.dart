import 'dart:async';

import 'package:bis/database/repositories/order_item_repository.dart';
import 'package:bis/shared/cache/cache_controller.dart';
import 'package:bis/database/repositories/product_repository.dart';
import 'package:bis/modules/product_brand_search/product_brand_search_arguments.dart';
import 'package:bis/modules/product_family_search/product_family_search_arguments.dart';
import 'package:bis/shared/models/order_item.dart';
import 'package:bis/shared/models/product.dart';
import 'package:bis/shared/models/product_brand.dart';
import 'package:bis/shared/models/product_family.dart';
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/widgets/alert_dialog/alert_dialog_widget.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

enum ProductSortOption {
  nameAsc,
  nameDesc,
  codeAsc,
  priceAsc,
  priceDesc,
  stockDesc,
  brandAsc,
}

extension ProductSortOptionLabel on ProductSortOption {
  String get label {
    switch (this) {
      case ProductSortOption.nameAsc:
        return 'Nome A–Z';
      case ProductSortOption.nameDesc:
        return 'Nome Z–A';
      case ProductSortOption.codeAsc:
        return 'Código';
      case ProductSortOption.priceAsc:
        return 'Menor preço';
      case ProductSortOption.priceDesc:
        return 'Maior preço';
      case ProductSortOption.stockDesc:
        return 'Maior estoque';
      case ProductSortOption.brandAsc:
        return 'Marca';
    }
  }
}

class ProductSearchController {
  final queryController = TextEditingController();
  final brandController = TextEditingController();
  final familyController = TextEditingController();
  late Map<String, dynamic> arguments;

  final _streamController = StreamController<List<Product>?>();
  Stream<List<Product>?> get stream => _streamController.stream;

  ProductBrand? brand;
  ProductFamily? family;
  ProductSortOption sortOption = ProductSortOption.nameAsc;
  List<Product> _results = [];

  void init(Map<String, dynamic> arguments) async {
    this.arguments = arguments;
  }

  Future<void> query() async {
    _streamController.sink.add(null);
    await CacheController.instance.ensureProducts();
    String query = queryController.text;
    final result = await ProductRepository.instance.query(
      companyUnitId: arguments['companyUnitId']!,
      priceListId: arguments['priceListId']!,
      grupoDescParc: arguments['grupoDescParc']!,
      productId: query,
      barCode: query,
      productName: query,
      brandName: brand?.name ?? '',
      familyName: family?.name ?? '',
    );
    _results = result;
    _emitSorted();
  }

  void setSortOption(ProductSortOption option) {
    if (sortOption == option) return;
    sortOption = option;
    _emitSorted();
  }

  void _emitSorted() {
    if (_streamController.isClosed) return;
    final sorted = List<Product>.from(_results);
    sorted.sort(_compare);
    _streamController.sink.add(sorted);
  }

  int _compare(Product a, Product b) {
    switch (sortOption) {
      case ProductSortOption.nameAsc:
        return _compareText(a.name, b.name);
      case ProductSortOption.nameDesc:
        return _compareText(b.name, a.name);
      case ProductSortOption.codeAsc:
        return _compareText(a.productId, b.productId);
      case ProductSortOption.priceAsc:
        return a.tagPrice.compareTo(b.tagPrice);
      case ProductSortOption.priceDesc:
        return b.tagPrice.compareTo(a.tagPrice);
      case ProductSortOption.stockDesc:
        return b.stock.compareTo(a.stock);
      case ProductSortOption.brandAsc:
        final byBrand = _compareText(a.brandName, b.brandName);
        return byBrand != 0 ? byBrand : _compareText(a.name, b.name);
    }
  }

  int _compareText(String a, String b) => a.toLowerCase().compareTo(b.toLowerCase());

  Future<void> searchBrand(BuildContext context) async {
    final result = await Navigator.pushNamed(context, '/search_product_brand', arguments: ProductBrandSearchArguments(companyUnitId: arguments['companyUnitId']!)) as ProductBrand?;
    if (result == null) return;

    brand = result;
    brandController.text = brand!.name;
    query();
  }

  void clearBrand() {
    brand = null;
    brandController.text = '';
    query();
  }

  Future<void> searchFamily(BuildContext context) async {
    final result = await Navigator.pushNamed(context, '/search_product_family', arguments: ProductFamilySearchArguments(companyUnitId: arguments['companyUnitId']!)) as ProductFamily?;
    if (result == null) return;

    family = result;
    familyController.text = family!.name;
    query();
  }

  void clearFamily() {
    family = null;
    familyController.text = '';
    query();
  }

  Future<void> select(BuildContext context, Product selection) async {
    final arguments = {
      'orderId': this.arguments['orderId'],
      'productId': selection.productId,
      'barCode': selection.barCode,
      'name': selection.name,
      'stock': selection.stock,
      'tagPrice': selection.tagPrice,
      'maximumDiscountPercentage': selection.maximumDiscountPercentage,
      'minimumPrice': selection.minimumPrice,
      'totalOrder': this.arguments['totalOrder'],
      'orderDiscountPercentage': this.arguments['orderDiscountPercentage'],
      'paymentTermDiscount': this.arguments['paymentTermDiscount'],
      'urlImage1': selection.urlImage1,
      'grupoDescProd': selection.grupoDescProd,
    };

    if (Settings.instance.rejectOutOfStockSale && selection.stock <= 0) {
      await notifyProduct(context, '📦 Sem estoque', 'Este produto está com estoque indisponível no momento.');
      return;
    }

    //Verifica se o item já foi adicionado
    List<OrderItem> _items = await OrderItemRepository.instance.findByOrderId(arguments['orderId']);
    final product = _items.where((e) => e.productId == selection.productId);

    if (product.isNotEmpty) {
      await notifyProduct(context, '🚫 Oops', 'Este produto já foi adicionado ao pedido.');
      return;
    }

    var result = await Navigator.pushNamed(context, '/order_item', arguments: arguments) as Map<String, dynamic>?;

    if (result != null) {
      result['productId'] = selection.productId;
      result['tagPrice'] = selection.tagPrice;
      Navigator.pop(context, result);
    }
  }

  String formatFourDigit(dynamic value) {
    return NumberFormat.currency(locale: 'pt_BR', name: '', decimalDigits: 4).format(value);
  }

  Future<void> notifyProduct(BuildContext context, String title, String message) async {
    AlertDialogWidget.show(context: context, title: title, message: message, positiveActionLabel: '✅ OK', positiveAction: () => Navigator.pop(context));
  }

  closeStream() => _streamController.close();
}
