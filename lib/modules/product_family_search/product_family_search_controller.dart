import 'dart:async';

import 'package:bis/database/repositories/product_family_repository.dart';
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
    final result =
        await ProductFamilyRepository.instance.query(companyUnitId, query);
    _streamController.sink.add(result);
  }

  void clearSearch() {
    queryController.text = '';
    query();
  }

  closeStream() => _streamController.close();
}
