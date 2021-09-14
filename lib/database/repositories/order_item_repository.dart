import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/order_item.dart';

class OrderItemRepository {
  OrderItemRepository._();
  static final OrderItemRepository instance = OrderItemRepository._();
  final String tableName = 'order_item';

  Future<List<OrderItem>> findByOrderId(int orderId) async {
    final db = await DBProvider.instance.database;
    final queryResult =
        await db.query(tableName, where: 'orderId = ?', whereArgs: [orderId]);
    return queryResult.isNotEmpty
        ? queryResult.map((e) => OrderItem.fromMap(e)).toList()
        : [];
  }

  Future<int> insert(OrderItem orderItem) async {
    final db = await DBProvider.instance.database;
    final id = await db.insert(tableName, orderItem.toMap());
    return id;
  }

  Future<void> update(OrderItem orderItem) async {
    final db = await DBProvider.instance.database;
    await db.update(tableName, orderItem.toMap(),
        where: 'id = ?', whereArgs: [orderItem.id]);
  }

  Future<void> delete(OrderItem orderItem) async {
    final db = await DBProvider.instance.database;
    await db.delete(tableName, where: 'id = ?', whereArgs: [orderItem.id]);
  }
}
