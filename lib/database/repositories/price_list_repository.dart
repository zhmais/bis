import 'package:bis/apis/app/methods/get_price_lists.dart';
import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/price_list.dart';

class PriceListRepository {
  PriceListRepository._();
  static final PriceListRepository instance = PriceListRepository._();
  final String tableName = 'price_list';

  Future<List<PriceList>> all(int idEmpresa) async {
    final db = await DBProvider.instance.database;
    var queryResult = await db.query(tableName, where: 'companyUnitId = $idEmpresa', orderBy: 'name');
    return queryResult.isNotEmpty ? queryResult.map((e) => PriceList.fromMap(e)).toList() : [];
  }

  Future<PriceList?> findByPriceListId(int idEmpresa, int priceListId) async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(tableName, where: 'companyUnitId = $idEmpresa AND code = $priceListId');
    return queryResult.isEmpty ? null : PriceList.fromMap(queryResult.single);
  }

  /*Future<PriceList?> findByCode(int idEmpresa, int code) async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(tableName, where: 'companyUnitId = $idEmpresa AND code = $code');
    return queryResult.isEmpty ? null : PriceList.fromMap(queryResult.single);
  }*/

  Future<List<PriceList>> query({
    required int companyUnitId,
    required List<int> validCodes,
    String? query,
  }) async {
    final db = await DBProvider.instance.database;
    var where = "companyUnitId = $companyUnitId AND code IN (${validCodes.map((e) => e).join(', ')})";
    if (query!.isNotEmpty) {
      where += " AND (code LIKE '%$query%' OR name LIKE '%$query%')";
    }

    var queryResult = await db.query(tableName, where: where, orderBy: 'name');
    return queryResult.isNotEmpty ? queryResult.map((e) => PriceList.fromMap(e)).toList() : [];
  }

  Future<void> batchUpdateData(List<GetPriceListResponse> priceLists) async {
    final db = await DBProvider.instance.database;

    await db.transaction((txn) async {
      final batch = txn.batch();

      batch.delete(tableName);

      for (final pl in priceLists) {
        batch.execute(
            'INSERT INTO $tableName (companyUnitId, priceListId, representativeId, code, name) '
            'VALUES (?, ?, ?, ?, ?);',
            [
              pl.companyUnitId,
              pl.priceListId,
              pl.representativeId,
              pl.code,
              pl.name,
            ]);
      }
      await batch.commit(noResult: true);
    });
  }
}
