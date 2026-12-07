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

  /// IDs locais negativos evitam colisão com IDs positivos do servidor no [updateId].
  Future<int> insert(Order order) async {
    final db = await DBProvider.instance.database;
    final map = Map<String, dynamic>.from(order.toMap())..remove('id');
    final minRows = await db.rawQuery('SELECT MIN(id) as m FROM \'order\'');
    final minId = minRows.first['m'] as int?;
    final localId = (minId == null || minId > -1) ? -1 : minId - 1;
    map['id'] = localId;
    await db.insert(table, map);
    return localId;
  }

  Future<void> update(Order order) async {
    final db = await DBProvider.instance.database;
    await db.update(table, order.toMap(), where: 'id = ?', whereArgs: [order.id]);
  }

  /// Promove o id local para o id do servidor e realinha os itens.
  ///
  /// Após syncs anteriores, o autoincremento do SQLite pode ocupar a faixa de
  /// IDs do servidor. Se [newId] já existir:
  /// - pedido já sincronizado → remove o rascunho local e aponta os itens;
  /// - rascunho local → relocaciona para um id negativo livre e então promove.
  Future<void> updateId(Order order, int newId) async {
    final oldId = order.id;
    if (oldId == null || oldId == newId) return;

    final db = await DBProvider.instance.database;
    await db.transaction((txn) async {
      final conflict = await txn.query(table, where: 'id = ?', whereArgs: [newId]);
      if (conflict.isNotEmpty) {
        final existing = Order.fromMap(conflict.first);
        if (existing.synced) {
          await txn.delete(table, where: 'id = ?', whereArgs: [oldId]);
          await txn.rawUpdate(
            'UPDATE order_item SET orderId = ? WHERE orderId = ?',
            [newId, oldId],
          );
          return;
        }

        final minRows = await txn.rawQuery('SELECT MIN(id) as m FROM \'order\'');
        final minId = minRows.first['m'] as int?;
        final relocationId = (minId == null || minId > -1) ? -1 : minId - 1;

        await txn.rawUpdate(
          'UPDATE \'order\' SET id = ? WHERE id = ?',
          [relocationId, newId],
        );
        await txn.rawUpdate(
          'UPDATE order_item SET orderId = ? WHERE orderId = ?',
          [relocationId, newId],
        );
      }

      await txn.rawUpdate(
        'UPDATE \'order\' SET id = ? WHERE id = ?',
        [newId, oldId],
      );
      await txn.rawUpdate(
        'UPDATE order_item SET orderId = ? WHERE orderId = ?',
        [newId, oldId],
      );
    });
  }

  Future<void> delete(Order order) async {
    final db = await DBProvider.instance.database;
    await db.delete(table, where: 'id = ?', whereArgs: [order.id]);
  }
}
