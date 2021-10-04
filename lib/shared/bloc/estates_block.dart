import 'dart:async';

import 'package:bis/database/repositories/estate_repository.dart';
import 'package:bis/shared/models/estate.dart';

class EstatesBloc {
  final _blocController = StreamController<List<Estate>?>();
  Stream<List<Estate>?> get stream => _blocController.stream;

  void getEstates() async {
    final result = await EstateRepository.instance.all();
    _blocController.sink.add(result);
  }

  void query({String? query}) async {
    _blocController.sink.add(null);
    final result = await EstateRepository.instance.query(query);
    _blocController.sink.add(result);
  }

  closeStream() {
    _blocController.close();
  }
}
