import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/order.dart';

class OrderRepository {
  OrderRepository._();
  static final OrderRepository instance = OrderRepository._();
  final String table = '\'order\'';

  Future<List<Order>> all() async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(table, orderBy: 'id DESC');
    return queryResult.isNotEmpty
        ? queryResult.map((e) => Order.fromMap(e)).toList()
        : [];
  }

  Future<Order?> findById(int id) async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(table, where: 'id = ?', whereArgs: [id]);
    return queryResult.isNotEmpty ? Order.fromMap(queryResult.single) : null;
  }

  Future<int> todaySales() async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.rawQuery('select COUNT(*) as count '
        'from \'order\' '
        'WHERE DATE(datetime(datecreated/1000, \'unixepoch\', \'localtime\')) = date(\'now\', \'localtime\')');
    return queryResult.isNotEmpty
        ? queryResult.single['count'] as int? ?? 0
        : 0;
  }

  Future<double> todaySalesValue() async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.rawQuery('select SUM(total) as sum '
        'from \'order\' '
        'WHERE DATE(datetime(datecreated/1000, \'unixepoch\', \'localtime\')) = date(\'now\', \'localtime\')');
    return queryResult.isNotEmpty
        ? queryResult.single['sum'] as double? ?? 0.0
        : 0.0;
  }

  Future<int> insert(Order order) async {
    final db = await DBProvider.instance.database;
    final id = await db.insert(table, order.toMap());
    return id;
  }

  Future<void> update(Order order) async {
    final db = await DBProvider.instance.database;
    await db
        .update(table, order.toMap(), where: 'id = ?', whereArgs: [order.id]);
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
