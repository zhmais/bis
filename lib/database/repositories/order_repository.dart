import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/order.dart';

class OrderRepository {
  OrderRepository._();
  static final OrderRepository instance = OrderRepository._();
  final String tableName = '\'order\'';

  Future<List<Order>> all() async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(tableName, orderBy: 'id');
    return queryResult.isNotEmpty
        ? queryResult.map((e) => Order.fromMap(e)).toList()
        : [];
  }

  Future<Order?> findById(int id) async {
    final db = await DBProvider.instance.database;
    final queryResult =
        await db.query(tableName, where: 'id = ?', whereArgs: [id]);
    return queryResult.isNotEmpty ? Order.fromMap(queryResult.single) : null;
  }

  Future<int> insert(Order order) async {
    final db = await DBProvider.instance.database;
    final id = await db.insert(tableName, order.toMap());
    return id;
  }

  Future<void> update(Order order) async {
    final db = await DBProvider.instance.database;
    await db.update(tableName, order.toMap(),
        where: 'id = ?', whereArgs: [order.id]);
  }
}
