import 'dart:async';

import 'package:bis/database/repositories/region_repository.dart';
import 'package:bis/shared/models/region.dart';
import 'package:flutter/cupertino.dart';

class RegionSearchController {
  final queryController = TextEditingController();

  final _streamController = StreamController<List<Region>?>();
  Stream<List<Region>?> get stream => _streamController.stream;

  void query({String? query}) async {
    _streamController.sink.add(null);
    final result = await RegionRepository.instance.query(query);
    _streamController.sink.add(result);
  }

  void clearSearch() {
    queryController.text = '';
    query();
  }

  closeStream() => _streamController.close();
}
