import 'package:bis/apis/app/methods/get_product_families.dart';
import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/product_family.dart';

class ProductFamilyRepository {
  ProductFamilyRepository._();
  static final ProductFamilyRepository instance = ProductFamilyRepository._();
  final String tableName = 'product_family';

  Future<List<ProductFamily>> all() async {
    final db = await DBProvider.instance.database;
    var queryResult = await db.query(tableName, orderBy: 'name');
    return queryResult.isNotEmpty ? queryResult.map((e) => ProductFamily.fromMap(e)).toList() : [];
  }

  Future<List<ProductFamily>> query(String? query) async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(
      tableName,
      where: '(name LIKE ? OR id LIKE ?)',
      whereArgs: ['%${query ?? ''}%', '${query ?? ''}%'],
      orderBy: 'name',
    );
    return queryResult.isNotEmpty ? queryResult.map((e) => ProductFamily.fromMap(e)).toList() : [];
  }

  Future<List<ProductFamily>> findByCompanyUnitId() async {
    final db = await DBProvider.instance.database;
    var queryResult = await db.query(tableName, orderBy: 'name');
    return queryResult.isNotEmpty ? queryResult.map((e) => ProductFamily.fromMap(e)).toList() : [];
  }

  Future<void> batchUpdateData(List<GetProductFamilyResponse> productFamilies) async {
    final db = await DBProvider.instance.database;

    await db.transaction((txn) async {
      final batch = txn.batch();

      batch.delete(tableName, where: 'productFamilyId NOT IN (${productFamilies.map((e) => '\'${e.productFamilyId}\'').toSet().join(', ')})');

      for (final pf in productFamilies) {
        batch.execute(
            'INSERT OR REPLACE INTO $tableName (id, productFamilyId, name) '
            'VALUES ((SELECT id FROM $tableName WHERE productFamilyId = ?), ?, ?);',
            [pf.productFamilyId, pf.productFamilyId, pf.name]);
      }
      await batch.commit(noResult: true);
    });
  }
}
