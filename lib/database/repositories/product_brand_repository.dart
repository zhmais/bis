import 'package:bis/apis/app/methods/get_product_brands.dart';
import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/product_brand.dart';

class ProductBrandRepository {
  ProductBrandRepository._();
  static final ProductBrandRepository instance = ProductBrandRepository._();
  final String tableName = 'product_brand';

  Future<List<ProductBrand>> all() async {
    final db = await DBProvider.instance.database;
    var queryResult = await db.query(tableName, orderBy: 'productBrandName');
    return queryResult.isNotEmpty
        ? queryResult.map((e) => ProductBrand.fromMap(e)).toList()
        : [];
  }

  Future<void> batchInsert(List<GetProductBrandResponse> brands) async {
    final db = await DBProvider.instance.database;

    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final brand in brands) {
        batch.insert(tableName, {
          'companyUnitId': brand.companyUnitId,
          'productBrandId': brand.productBrandId,
          'name': brand.name,
        });
      }
      await batch.commit(noResult: true);
    });
  }
}
