import 'dart:async';

import 'package:bis/database/repositories/company_unit_repository.dart';
import 'package:bis/shared/models/company_unit.dart';

class CompanyUnitBloc {
  final _blocController = StreamController<List<CompanyUnit>?>();
  Stream<List<CompanyUnit>?> get stream => _blocController.stream;

  void getEstates() async {
    final result = await CompanyUnitRepository.instance.all();
    _blocController.sink.add(result);
  }

  void query({String? query}) async {
    _blocController.sink.add(null);
    final result = await CompanyUnitRepository.instance.query(
      id: int.tryParse(query ?? ''),
      socialName: query,
      fantasyName: query,
    );
    _blocController.sink.add(result);
  }

  closeStream() {
    _blocController.close();
  }
}
