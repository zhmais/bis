import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/customer_model.dart';

class CustomerRepository {
  final String tableName = 'customer';

  Future<int> create(CustomerModel customer) async {
    final db = await DBProvider.instance.database;
    return await db.insert(tableName, customer.toMap());
  }

  Future<int> update(CustomerModel customer) async {
    final db = await DBProvider.instance.database;
    return await db.update(tableName, customer.toMap(),
        where: 'id = ?', whereArgs: [customer.id]);
  }

  Future<int> delete(CustomerModel customer) async {
    final db = await DBProvider.instance.database;
    return db.delete(tableName, where: 'id = ?', whereArgs: [customer.id]);
  }

  Future<List<CustomerModel>> all() async {
    final db = await DBProvider.instance.database;
    var queryResult = await db.query(tableName, orderBy: 'fantasyName');
    return queryResult.isNotEmpty
        ? queryResult.map((e) => CustomerModel.fromMap(e)).toList()
        : [];
  }

  Future<CustomerModel?> get(int id) async {
    final db = await DBProvider.instance.database;
    var result = await db.query(tableName, where: 'id = ?', whereArgs: [id]);
    return result.isNotEmpty ? CustomerModel.fromMap(result.first) : null;
  }
}
