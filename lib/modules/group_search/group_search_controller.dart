import 'dart:async';

import 'package:bis/database/repositories/group_repository.dart';
import 'package:bis/shared/models/group.dart';
import 'package:flutter/cupertino.dart';

class GroupSearchController {
  final queryController = TextEditingController();

  final _streamController = StreamController<List<Group>?>();
  Stream<List<Group>?> get stream => _streamController.stream;

  void query({String? query}) async {
    _streamController.sink.add(null);
    final result = await GroupRepository.instance.query(query);
    _streamController.sink.add(result);
  }

  void clearSearch() {
    queryController.text = '';
    query();
  }

  closeStream() => _streamController.close();
}
