import 'package:bis/apis/app/methods/get_customers.dart';
import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/customer.dart';

class CustomerRepository {
  CustomerRepository._();
  static final CustomerRepository instance = CustomerRepository._();
  final String tableName = 'customer';

  Future<int> create(Customer customer) async {
    final db = await DBProvider.instance.database;
    return await db.insert(tableName, customer.toMap());
  }

  Future<int> update(Customer customer) async {
    final db = await DBProvider.instance.database;
    return await db.update(tableName, customer.toMap(),
        where: 'id = ?', whereArgs: [customer.id]);
  }

  Future<int> delete(Customer customer) async {
    final db = await DBProvider.instance.database;
    return db.delete(tableName, where: 'id = ?', whereArgs: [customer.id]);
  }

  Future<List<Customer>> all() async {
    final db = await DBProvider.instance.database;
    var queryResult = await db.query(tableName, orderBy: 'fantasyName');
    return queryResult.isNotEmpty
        ? queryResult.map((e) => Customer.fromMap(e)).toList()
        : [];
  }

  Future<Customer?> findByCustomerId(int customerId) async {
    final db = await DBProvider.instance.database;
    var queryResult = await db
        .query(tableName, where: 'customerId = ?', whereArgs: [customerId]);
    return queryResult.isNotEmpty ? Customer.fromMap(queryResult.first) : null;
  }

  Future<List<Customer>> findByNotSynced() async {
    final db = await DBProvider.instance.database;
    var queryResult =
        await db.query(tableName, where: 'synced = ?', whereArgs: [0]);
    return queryResult.isNotEmpty
        ? queryResult.map((e) => Customer.fromMap(e)).toList()
        : [];
  }

  Future<Customer?> get(int id) async {
    final db = await DBProvider.instance.database;
    var result = await db.query(tableName, where: 'id = ?', whereArgs: [id]);
    return result.isNotEmpty ? Customer.fromMap(result.first) : null;
  }

  Future<void> batchInsert(List<GetCustomerResponse> customers) async {
    final db = await DBProvider.instance.database;

    await db.transaction((txn) async {
      final batch = txn.batch();
      for (var customer in customers) {
        batch.insert(tableName, {
          'customerId': customer.id,
          'representativeId': customer.representativeId,
          'cityId': customer.cityId,
          'groupId': customer.groupId,
          'regionId': customer.regionId,
          'socialName': customer.socialName,
          'fantasyName': customer.fantasyName,
          'document': customer.document,
          'zipCode': customer.zipCode,
          'address': customer.address,
          'addressNumber': customer.addressNumber,
          'addressComplement': customer.addressComplement,
          'neighborhood': customer.neighborhood,
          'note': customer.note,
          'synced': 1 // true
        });
      }
      await batch.commit(noResult: true);
    });
  }
}


// batch.update(
//     tableName,
//     {
//       'cityId': customer.cityId,
//       'groupId': customer.groupId,
//       'regionId': customer.regionId,
//       'fantasyName': customer.fantasyName,
//       'zipCode': customer.zipCode,
//       'address': customer.address,
//       'addressNumber': customer.addressNumber,
//       'addressComplement': customer.addressComplement,
//       'neighborhood': customer.neighborhood,
//       'note': customer.note
//     },
//     where: 'customerId = ?',
//     whereArgs: [customer.id]);