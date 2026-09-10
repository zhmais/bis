import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/order.dart';

class OrderRepository {
  OrderRepository._();
  static final OrderRepository instance = OrderRepository._();
  final String table = '\'order\'';

  Future<List<Order>> all() async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(table, orderBy: 'id DESC');
    return queryResult.isNotEmpty ? queryResult.map((e) => Order.fromMap(e)).toList() : [];
  }

  Future<Order?> findById(int id) async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(table, where: 'id = ?', whereArgs: [id]);
    return queryResult.isNotEmpty ? Order.fromMap(queryResult.single) : null;
  }

  Future<int> todaySales() async {
    final orders = await all();
    return orders.where((o) => o.isTodaySale).length;
  }

  Future<double> todaySalesValue() async {
    final orders = await all();
    return orders.where((o) => o.isTodaySale).fold<double>(0.0, (sum, o) => sum + o.total);
  }

  Future<int> insert(Order order) async {
    final db = await DBProvider.instance.database;
    final id = await db.insert(table, order.toMap());
    return id;
  }

  Future<void> update(Order order) async {
    final db = await DBProvider.instance.database;
    await db.update(table, order.toMap(), where: 'id = ?', whereArgs: [order.id]);
  }

  Future<void> updateId(Order order, int newId) async {
    final db = await DBProvider.instance.database;
    await db.rawUpdate(
      'UPDATE \'order\' SET id = ? WHERE id = ?',
      [newId, order.id],
    );
  }

  Future<void> delete(Order order) async {
    final db = await DBProvider.instance.database;
    await db.delete(table, where: 'id = ?', whereArgs: [order.id]);
  }
}
