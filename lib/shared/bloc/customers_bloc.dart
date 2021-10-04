import 'dart:async';

import 'package:bis/database/repositories/customer_repository.dart';
import 'package:bis/shared/models/customer.dart';

class CustomersBloc {
  final _blocController = StreamController<List<Customer>?>();
  Stream<List<Customer>?> get stream => _blocController.stream;

  void query({int? customerId, String? uf, String? city, String? query}) async {
    _blocController.sink.add(null);
    final result = await CustomerRepository.instance.query(
      customerId: customerId,
      uf: uf,
      cityName: city,
      socialName: query,
      fantasyName: query,
    );
    _blocController.sink.add(result);
  }

  closeStream() {
    _blocController.close();
  }
}
