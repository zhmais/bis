import 'dart:async';

import 'package:bis/database/repositories/city_repository.dart';
import 'package:bis/shared/models/city.dart';

class CitiesBloc {
  final _blocController = StreamController<List<City>?>();
  Stream<List<City>?> get stream => _blocController.stream;

  void getEstates({String? uf}) async {
    final result = await CityRepository.instance.findByUf(uf ?? '');
    _blocController.sink.add(result);
  }

  void query({String? uf, String? query}) async {
    _blocController.sink.add(null);
    final result = await CityRepository.instance.query(uf ?? '', query ?? '');
    _blocController.sink.add(result);
  }

  closeStream() {
    _blocController.close();
  }
}
