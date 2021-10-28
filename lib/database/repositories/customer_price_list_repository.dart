import 'package:bis/apis/app/methods/get_customer_price_list.dart';
import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/customer_price_list.dart';

class CustomerPriceListRepository {
  CustomerPriceListRepository._();
  static final CustomerPriceListRepository instance =
      CustomerPriceListRepository._();
  final String tableName = 'customer_price_list';

  Future<List<CustomerPriceList>> findByCustomerId(int customerId) async {
    final db = await DBProvider.instance.database;
    final queryResult = await db
        .query(tableName, where: 'customerId = ?', whereArgs: [customerId]);
    return queryResult.isEmpty
        ? []
        : queryResult.map((e) => CustomerPriceList.fromMap(e)).toList();
  }

  Future<void> batchUpdateData(List<PriceListResponseItem> items) async {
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
