import 'package:bis/database/repositories/product_repository.dart';
import 'package:bis/shared/models/product.dart';
import 'package:bis/shared/models/product_brand.dart';
import 'package:bis/shared/models/product_family.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ProductSearchController {
  final queryController = TextEditingController();
  late Map<String, dynamic> arguments;

  List<Product> _products = [];
  List<Product> get products => _products;

  List<ProductBrand> brands = [];
  ProductBrand? brand;

  List<ProductFamily> families = [];
  ProductFamily? family;

  void init(Map<String, dynamic> arguments) async {
    this.arguments = arguments;

    brands = arguments['brands'];
    brands.insert(
        0,
        ProductBrand(
          id: 0,
          companyUnitId: arguments['companyUnitId']!,
          productBrandId: 0,
          name: 'Tudo',
        ));
    brand = brands.first;

    families = arguments['families'];
    families.insert(
        0,
        ProductFamily(
          id: 0,
          companyUnitId: arguments['companyUnitId']!,
          productFamilyId: 0,
          name: 'Tudo',
        ));
    family = families.first;
  }

  Future<void> search() async {
    String query = queryController.text;
    _products = await ProductRepository.instance.query(
        companyUnitId: arguments['companyUnitId']!,
        priceListId: arguments['priceListId']!,
        name: query,
        brandName: brand!.id == 0 ? '' : brand!.name,
        familyName: family!.id == 0 ? '' : family!.name);
  }

  Future<void> select(BuildContext context, Product select) async {
    final arguments = {
      'name': select.name,
      'stock': select.stock,
      'tagPrice': select.tagPrice,
      // 'discountValue': select.discountValue,
      // 'discountPercentage': select.discountPercentage,
      // 'salePrice': select.tagPrice - select.discountValue,
      'totalOrder': this.arguments['totalOrder'],
      'orderDiscountPercentage': this.arguments['orderDiscountPercentage']
    };

    var result =
        await Navigator.pushNamed(context, '/order_item', arguments: arguments)
            as Map<String, dynamic>?;

    if (result != null) {
      result['productId'] = select.productId;
      result['tagPrice'] = select.tagPrice;
      Navigator.pop(context, result);
    }
  }

  String formatFourDigit(dynamic value) {
    return NumberFormat.currency(locale: 'pt_BR', name: '', decimalDigits: 4)
        .format(value);
  }
}
