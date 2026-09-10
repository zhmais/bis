import 'package:bis/apis/app/methods/get_customers.dart';
import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/customer.dart';

class CustomerRepository {
  CustomerRepository._();
  static final CustomerRepository instance = CustomerRepository._();
  final String tableName = 'customer';

  Future<int> insert(Customer customer) async {
    final db = await DBProvider.instance.database;
    return await db.insert(tableName, customer.toMap());
  }

  Future<int> update(Customer customer) async {
    final db = await DBProvider.instance.database;
    return await db.update(tableName, customer.toMap(), where: 'id = ?', whereArgs: [customer.id]);
  }

  Future<int> delete(Customer customer) async {
    final db = await DBProvider.instance.database;
    return db.delete(tableName, where: 'id = ?', whereArgs: [customer.id]);
  }

  Future<List<Customer>> all() async {
    final db = await DBProvider.instance.database;
    var queryResult = await db.query(tableName, orderBy: 'fantasyName');
    return queryResult.isNotEmpty ? queryResult.map((e) => Customer.fromMap(e)).toList() : [];
  }

  Future<List<Customer>> query({
    int? customerId,
    String? socialName,
    String? fantasyName,
    String? uf,
    String? cityName,
    String? document,
  }) async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(tableName, where: '(customerId = ? OR socialName LIKE ? OR fantasyName LIKE ? OR document LIKE ?) AND (uf LIKE ? AND cityName LIKE ?)', whereArgs: [customerId ?? '', '%${socialName ?? ''}%', '%${fantasyName ?? ''}%', '%${document ?? ''}%', '${uf ?? ''}%', '${cityName ?? ''}%'], orderBy: 'fantasyName');

    return queryResult.isNotEmpty ? queryResult.map((e) => Customer.fromMap(e)).toList() : [];
  }

  Future<Customer?> findByCustomerId(int customerId) async {
    final db = await DBProvider.instance.database;
    var queryResult = await db.query(tableName, where: 'customerId = ?', whereArgs: [customerId]);
    return queryResult.isNotEmpty ? Customer.fromMap(queryResult.first) : null;
  }

  Future<List<Customer>> findByNotSynced() async {
    final db = await DBProvider.instance.database;
    var queryResult = await db.query(tableName, where: 'synced = ?', whereArgs: [0]);
    return queryResult.isNotEmpty ? queryResult.map((e) => Customer.fromMap(e)).toList() : [];
  }

  Future<Customer?> findById(int id) async {
    final db = await DBProvider.instance.database;
    var result = await db.query(tableName, where: 'id = ?', whereArgs: [id]);
    return result.isNotEmpty ? Customer.fromMap(result.single) : null;
  }

  Future<void> batchUpdateData(List<GetCustomerResponse> customers) async {
    final db = await DBProvider.instance.database;

    await db.transaction((txn) async {
      final batch = txn.batch();

      batch.delete(tableName,
          where: 'customerId NOT IN (${customers.map((e) => '\'${e.customerId}\'').toSet().join(', ')}) '
              'AND representativeId NOT IN (${customers.map((e) => '\'${e.representativeId}\'').toSet().join(', ')})');

      for (final c in customers) {
        final existing = await txn.query(
          tableName,
          columns: ['email', 'note', 'phone'],
          where: 'customerId = ? AND representativeId = ?',
          whereArgs: [c.customerId, c.representativeId],
        );
        final previous = existing.isNotEmpty ? existing.first : const <String, Object?>{};
        final email = _keepIfIncomingEmpty(c.email, previous['email']);
        final note = _keepIfIncomingEmpty(c.note, previous['note']);
        final phone = _keepIfIncomingEmpty(c.phone, previous['phone']);

        batch.execute(
          'INSERT OR REPLACE INTO $tableName (id, customerId, representativeId, cityId, groupId, regionId, socialName, fantasyName, document, estateRegistration, phone, email, cityName, uf, zipCode, address, addressNumber, addressComplement, neighborhood, note, priceListCode, synced, quantTitlesDelay, quantTitlesAlert, grupoDescParc, grupoCondicao) '
          'VALUES ((SELECT id FROM $tableName WHERE customerId = ? AND representativeId = ?), ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?);',
          [
            c.customerId,
            c.representativeId,
            c.customerId,
            c.representativeId,
            c.cityId,
            c.groupId,
            c.regionId,
            c.socialName,
            c.fantasyName,
            c.document,
            c.estateRegistration,
            phone,
            email,
            c.cityName,
            c.uf,
            c.zipCode,
            c.address,
            c.addressNumber,
            c.addressComplement,
            c.neighborhood,
            note,
            c.priceListCode,
            true,
            c.quantTitlesDelay,
            c.quantTitlesAlert,
            c.grupoDescParc,
            c.grupoCondicao,
          ],
        );
      }
      await batch.commit(noResult: true);
    });
  }

  String? _keepIfIncomingEmpty(String? incoming, Object? existing) {
    final next = incoming?.trim() ?? '';
    if (next.isNotEmpty) return next;
    final previous = existing?.toString().trim() ?? '';
    return previous.isEmpty ? next : previous;
  }
}
