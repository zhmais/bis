import 'package:bis/apis/app/methods/get_product_brands.dart';
import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/product_brand.dart';

class ProductBrandRepository {
  ProductBrandRepository._();
  static final ProductBrandRepository instance = ProductBrandRepository._();
  final String tableName = 'product_brand';

  Future<List<ProductBrand>> all() async {
    final db = await DBProvider.instance.database;
    var queryResult = await db.query(tableName, orderBy: 'name');
    return queryResult.isNotEmpty
        ? queryResult.map((e) => ProductBrand.fromMap(e)).toList()
        : [];
  }

  Future<List<ProductBrand>> query(int companyUnitId, String? query) async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(
      tableName,
      where: 'companyUnitId = ? AND name LIKE ?',
      whereArgs: [companyUnitId, '${query ?? ''}%'],
      orderBy: 'name',
    );
    return queryResult.isNotEmpty
        ? queryResult.map((e) => ProductBrand.fromMap(e)).toList()
        : [];
  }

  Future<List<ProductBrand>> findByCompanyUnitId(int companyUnitId) async {
    final db = await DBProvider.instance.database;
    var queryResult = await db.query(tableName,
        where: 'companyUnitId = ?',
        whereArgs: [companyUnitId],
        orderBy: 'name');
    return queryResult.isNotEmpty
        ? queryResult.map((e) => ProductBrand.fromMap(e)).toList()
        : [];
  }

  Future<void> batchUpdateData(
      List<GetProductBrandResponse> productBrands) async {
    final db = await DBProvider.instance.database;

    await db.transaction((txn) async {
      final batch = txn.batch();

      batch.delete(tableName,
          where:
              'companyUnitId NOT IN (${productBrands.map((e) => '\'${e.companyUnitId}\'').toSet().join(', ')}) '
              'AND productBrandId NOT IN (${productBrands.map((e) => '\'${e.productBrandId}\'').toSet().join(', ')})');

      for (final pb in productBrands) {
        batch.execute(
            'INSERT OR REPLACE INTO $tableName (id, companyUnitId, productBrandId, name) '
            'VALUES ((SELECT id FROM $tableName WHERE companyUnitId = ? AND productBrandId = ?), ?, ?, ?);',
            [
              pb.companyUnitId,
              pb.productBrandId,
              pb.companyUnitId,
              pb.productBrandId,
              pb.name
            ]);
      }
      await batch.commit(noResult: true);
    });
  }
}
