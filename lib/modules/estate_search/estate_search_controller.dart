import 'dart:async';

import 'package:bis/database/repositories/estate_repository.dart';
import 'package:bis/shared/models/estate.dart';
import 'package:flutter/material.dart';

class EstateSearchController {
  final queryController = TextEditingController();

  final _streamController = StreamController<List<Estate>?>();
  Stream<List<Estate>?> get stream => _streamController.stream;

  void query({String? query}) async {
    _streamController.sink.add(null);
    final result = await EstateRepository.instance.query(query);
    _streamController.sink.add(result);
  }

  void clearSearch() {
    queryController.text = '';
    query();
  }

  closeStream() => _streamController.close();
}
