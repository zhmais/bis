import 'dart:async';

import 'package:bis/apis/app/app_api.dart';
import 'package:bis/apis/app/methods/get_orders_items.dart';
import 'package:bis/modules/sales_items/sales_items_arguments.dart';
import 'package:bis/shared/settings.dart';

class SalesItemsController {
  final SalesItemsArguments arguments;

  final _streamController = StreamController<List<OrderItemsResponse>?>();
  Stream<List<OrderItemsResponse>?> get stream => _streamController.stream;

  int _results = 0;
  int get results => _results;

  double _totalGross = 0;
  double get totalGross => _totalGross;

  double _total = 0;
  double get total => _total;

  bool loaded = false;

  final myVars = Settings();

  SalesItemsController(this.arguments);

  Future<void> init() async {
    if (loaded) return;
    search();
    loaded = true;
  }

  Future<void> search() async {
    _streamController.add(null);
    final result = await AppApi.instance.getOrdersItems(companyUnitId: arguments.order.companyUnitId ?? 0, numPedido: arguments.order.orderId ?? 0);

    _results = result.orders.length;
    _totalGross = arguments.order.grossValue ?? 0.0;
    _total = arguments.order.value ?? 0.0;

    _streamController.sink.add(result.statusCode == 200 ? result.orders : []);
  }

  closeStream() => _streamController.close();
}
