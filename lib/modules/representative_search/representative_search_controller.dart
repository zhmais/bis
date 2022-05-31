import 'dart:async';

import 'package:bis/database/repositories/representatives_repository.dart';
import 'package:bis/shared/models/representatives.dart';
import 'package:flutter/material.dart';

class RepresentativeSearchController {
  final queryController = TextEditingController();

  final _streamController = StreamController<List<Representatives>?>();
  Stream<List<Representatives>?> get stream => _streamController.stream;

  void query({String? query}) async {
    _streamController.sink.add(null);
    final result = await RepresentativesRepository.instance.query(query);
    _streamController.sink.add(result);
  }

  void clearSearch() {
    queryController.text = '';
    query();
  }

  closeStream() => _streamController.close();
}
