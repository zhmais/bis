import 'dart:async';

import 'package:bis/database/repositories/city_repository.dart';
import 'package:bis/shared/models/city.dart';
import 'package:flutter/material.dart';

class CitySearchController {
  final queryController = TextEditingController();

  final _streamController = StreamController<List<City>?>();
  Stream<List<City>?> get stream => _streamController.stream;

  void query({String? uf, String? query}) async {
    _streamController.sink.add(null);
    final result = await CityRepository.instance.query(uf ?? '', query ?? '');
    _streamController.sink.add(result);
  }

  void clearSearch(String? uf) {
    queryController.text = '';
    query(uf: uf);
  }

  closeStream() => _streamController.close();
}
