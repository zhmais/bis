import 'dart:async';

import 'package:bis/database/repositories/product_brand_repository.dart';
import 'package:bis/shared/cache/cache_controller.dart';
import 'package:bis/shared/models/product_brand.dart';
import 'package:flutter/cupertino.dart';

class ProductBrandSearchController {
  final queryController = TextEditingController();

  final _streamController = StreamController<List<ProductBrand>?>();
  Stream<List<ProductBrand>?> get stream => _streamController.stream;

  final int companyUnitId;

  ProductBrandSearchController(this.companyUnitId);

  void query({String? query}) async {
    _streamController.sink.add(null);
    await CacheController.instance.ensureProductBrands();
    final result = await ProductBrandRepository.instance.query(query);
    _streamController.sink.add(result);
  }

  void clearSearch() {
    queryController.text = '';
    query();
  }

  closeStream() => _streamController.close();
}
