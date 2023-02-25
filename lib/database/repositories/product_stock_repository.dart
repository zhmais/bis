import 'package:bis/apis/app/methods/get_products_stock.dart';
import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/product_brand.dart';
import 'package:bis/shared/models/product_stock.dart';

class ProductStockRepository {
  ProductStockRepository._();
  static final ProductStockRepository instance = ProductStockRepository._();
  final String tableName = 'product_stock';

  Future<List<ProductStock>> all() async {
    final db = await DBProvider.instance.database;
    var queryResult = await db.query(tableName, orderBy: 'productBatch');
    return queryResult.isNotEmpty ? queryResult.map((e) => ProductStock.fromMap(e)).toList() : [];
  }

  Future<List<ProductStock>> query(String? query) async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(
      tableName,
      where: '(productId = ?)',
      whereArgs: ['${query ?? ''}'],
      orderBy: 'productBatch',
    );
    return queryResult.isNotEmpty ? queryResult.map((e) => ProductStock.fromMap(e)).toList() : [];
  }

  Future<List<ProductBrand>> findByCompanyUnitId() async {
    final db = await DBProvider.instance.database;
    var queryResult = await db.query(tableName, orderBy: 'productId');
    return queryResult.isNotEmpty ? queryResult.map((e) => ProductBrand.fromMap(e)).toList() : [];
  }

  Future<void> batchUpdateData(List<GetProductStockResponse> productStock) async {
    final db = await DBProvider.instance.database;

    await db.transaction((txn) async {
      final batch = txn.batch();

      batch.delete(tableName);

      for (final ps in productStock) {
        batch.execute(
            'INSERT INTO $tableName (companyUnitId, depositId, productId, productBatch, batchDate, stock) '
            'VALUES (?, ?, ?, ?, ?, ?);',
            [ps.companyUnitId, ps.depositId, ps.productId, ps.productBatch, ps.batchDate, ps.stock]);
      }
      await batch.commit(noResult: true);
    });
  }
}
