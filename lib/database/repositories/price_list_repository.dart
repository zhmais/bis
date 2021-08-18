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

  Future<void> batchUpdateData(List<GetPriceListResponse> priceLists) async {
    final db = await DBProvider.instance.database;

    await db.transaction((txn) async {
      final batch = txn.batch();

      batch.delete(tableName,
          where:
              'companyUnitId NOT IN (${priceLists.map((e) => '\'${e.companyUnitId}\'').join(', ')}) '
              'AND priceListId NOT IN (${priceLists.map((e) => '\'${e.priceListId}\'').join(', ')}) '
              'AND representativeId NOT IN (${priceLists.map((e) => '\'${e.representativeId}\'').join(', ')})');

      for (final pl in priceLists) {
        batch.execute(
            'INSERT OR REPLACE INTO $tableName (id, companyUnitId, priceListId, representativeId, name) '
            'VALUES ((SELECT id FROM $tableName WHERE companyUnitId = ? AND priceListId = ? AND representativeId = ?), ?, ?, ?, ?);',
            [
              pl.companyUnitId,
              pl.priceListId,
              pl.representativeId,
              pl.companyUnitId,
              pl.priceListId,
              pl.representativeId,
              pl.name
            ]);
      }
      await batch.commit(noResult: true);
    });
  }
}
