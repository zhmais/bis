import 'dart:async';

import 'package:bis/apis/app/app_api.dart';
import 'package:bis/apis/app/methods/get_orders.dart';

class SalesBloc {
  final _blocController = StreamController<List<OrderResponse>?>();
  Stream<List<OrderResponse>?> get stream => _blocController.stream;

  void search({
    int? companyUnitId,
    int? customerId,
    String? type,
    DateTime? initDate,
    DateTime? finalDate,
  }) async {
    _blocController.sink.add(null);
    final result = await AppApi.instance.getOrders(
      companyUnitId: companyUnitId,
      customerId: customerId,
      type: type,
      initDate: initDate,
      finalDate: finalDate,
    );
    print('>>> ${result.orders.length}');
    _blocController.sink.add(result.statusCode == 200 ? result.orders : []);
  }

  closeStream() {
    _blocController.close();
  }
}
