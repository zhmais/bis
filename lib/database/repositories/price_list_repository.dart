import 'package:bis/apis/app/methods/get_price_lists.dart';
import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/price_list.dart';

class PriceListRepository {
  PriceListRepository._();
  static final PriceListRepository instance = PriceListRepository._();
  final String tableName = 'price_list';

  Future<List<PriceList>> all() async {
    final db = await DBProvider.instance.database;
    var queryResult = await db.query(tableName, orderBy: 'name');
    return queryResult.isNotEmpty
        ? queryResult.map((e) => PriceList.fromMap(e)).toList()
        : [];
  }

  Future<void> batchInsert(List<GetPriceListResponse> priceLists) async {
    final db = await DBProvider.instance.database;

    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final price in priceLists) {
        batch.insert(tableName, {
          'companyUnitId': price.companyUnitId,
          'priceListId': price.priceListId,
          'representativeId': price.representativeId,
          'name': price.name
        });
      }
      await batch.commit(noResult: true);
    });
  }
}
