import 'package:bis/apis/app/methods/get_customer_payment_term.dart';
import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/customer_payment_term.dart';

class CustomerPaymentTermRepository {
  CustomerPaymentTermRepository._();
  static final CustomerPaymentTermRepository instance =
      CustomerPaymentTermRepository._();
  final String tableName = 'customer_payment_term';

  Future<List<CustomerPaymentTerm>> findByCustomerId(int customerId) async {
    final db = await DBProvider.instance.database;
    final queryResult = await db
        .query(tableName, where: 'customerId = ?', whereArgs: [customerId]);
    return queryResult.isEmpty
        ? []
        : queryResult.map((e) => CustomerPaymentTerm.fromMap(e)).toList();
  }

  Future<void> batchUpdateData(
      List<CustomerPaymentTermItemResponse> items) async {
    final db = await DBProvider.instance.database;

    await db.transaction((txn) async {
      final batch = txn.batch();
      batch.delete(tableName);

      for (var item in items) {
        batch.insert(tableName, item.toMap());
      }

      await batch.commit(noResult: true);
    });
  }
}
