import 'dart:async';

import 'package:bis/database/repositories/product_family_repository.dart';
import 'package:bis/shared/cache/cache_controller.dart';
import 'package:bis/shared/models/product_family.dart';
import 'package:flutter/cupertino.dart';

class ProdcutFamilySearchController {
  final queryController = TextEditingController();

  final _streamController = StreamController<List<ProductFamily>?>();
  Stream<List<ProductFamily>?> get stream => _streamController.stream;

  final int companyUnitId;

  ProdcutFamilySearchController(this.companyUnitId);

  void query({String? query}) async {
    _streamController.sink.add(null);
    await CacheController.instance.ensureProductFamilies();
    final result = await ProductFamilyRepository.instance.query(query);
    _streamController.sink.add(result);
  }

  void clearSearch() {
    queryController.text = '';
    query();
  }

  closeStream() => _streamController.close();
}
