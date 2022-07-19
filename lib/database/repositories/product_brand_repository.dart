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
    return queryResult.isNotEmpty ? queryResult.map((e) => ProductBrand.fromMap(e)).toList() : [];
  }

  Future<List<ProductBrand>> query(String? query) async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(
      tableName,
      where: '(id LIKE ? OR name LIKE ?)',
      whereArgs: ['%${query ?? ''}%', '%${query ?? ''}%'],
      orderBy: 'name',
    );
    return queryResult.isNotEmpty ? queryResult.map((e) => ProductBrand.fromMap(e)).toList() : [];
  }

  Future<List<ProductBrand>> findByCompanyUnitId() async {
    final db = await DBProvider.instance.database;
    var queryResult = await db.query(tableName, orderBy: 'name');
    return queryResult.isNotEmpty ? queryResult.map((e) => ProductBrand.fromMap(e)).toList() : [];
  }

  Future<void> batchUpdateData(List<GetProductBrandResponse> productBrands) async {
    final db = await DBProvider.instance.database;

    await db.transaction((txn) async {
      final batch = txn.batch();

      batch.delete(tableName, where: 'productBrandId NOT IN (${productBrands.map((e) => '\'${e.productBrandId}\'').toSet().join(', ')})');

      for (final pb in productBrands) {
        batch.execute(
            'INSERT OR REPLACE INTO $tableName (id, productBrandId, name) '
            'VALUES ((SELECT id FROM $tableName WHERE productBrandId = ?), ?, ?);',
            [pb.productBrandId, pb.productBrandId, pb.name]);
      }
      await batch.commit(noResult: true);
    });
  }
}
