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

  Future<PriceList?> findById(int id) async {
    final db = await DBProvider.instance.database;
    final queryResult =
        await db.query(tableName, where: 'id = ?', whereArgs: [id]);
    return queryResult.isEmpty ? null : PriceList.fromMap(queryResult.single);
  }

  Future<PriceList?> findByCode(int code) async {
    final db = await DBProvider.instance.database;
    final queryResult =
        await db.query(tableName, where: 'code = ?', whereArgs: [code]);
    return queryResult.isEmpty ? null : PriceList.fromMap(queryResult.single);
  }

  Future<PriceList?> findByPriceListId(int priceListId) async {
    final db = await DBProvider.instance.database;
    final queryResult = await db
        .query(tableName, where: 'priceListId = ?', whereArgs: [priceListId]);
    return queryResult.isNotEmpty
        ? PriceList.fromMap(queryResult.single)
        : null;
  }

  Future<List<PriceList>> query({
    required int companyUnitId,
    required List<int> validCodes,
    int? code,
    String? name,
  }) async {
    final db = await DBProvider.instance.database;
    var queryResult = await db.query(tableName,
        where:
            'companyUnitId = ? AND code IN (?) AND (code = ? OR name LIKE ?)',
        whereArgs: [
          companyUnitId,
          validCodes.map((e) => e).join(', '),
          code ?? '',
          '%${name ?? ''}%',
        ],
        orderBy: 'name');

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
              'companyUnitId NOT IN (${priceLists.map((e) => '\'${e.companyUnitId}\'').toSet().join(', ')}) '
              'AND priceListId NOT IN (${priceLists.map((e) => '\'${e.priceListId}\'').toSet().join(', ')}) '
              'AND representativeId NOT IN (${priceLists.map((e) => '\'${e.representativeId}\'').toSet().join(', ')})');

      for (final pl in priceLists) {
        batch.execute(
            'INSERT OR REPLACE INTO $tableName (id, companyUnitId, priceListId, representativeId, name, code) '
            'VALUES ((SELECT id FROM $tableName WHERE companyUnitId = ? AND priceListId = ? AND representativeId = ?), ?, ?, ?, ?, ?);',
            [
              pl.companyUnitId,
              pl.priceListId,
              pl.representativeId,
              pl.companyUnitId,
              pl.priceListId,
              pl.representativeId,
              pl.name,
              pl.code,
            ]);
      }
      await batch.commit(noResult: true);
    });
  }
}
