import 'package:bis/apis/app/methods/get_products.dart';
import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/product.dart';

class ProductRepository {
  ProductRepository._();
  static final ProductRepository instance = ProductRepository._();
  final String tableName = 'product';

  Future<List<Product>> all() async {
    final db = await DBProvider.instance.database;
    var queryResult = await db.query(tableName, orderBy: 'name');
    return queryResult.isNotEmpty
        ? queryResult.map((e) => Product.fromMap(e)).toList()
        : [];
  }

  Future<Product?> findById(int id) async {
    final db = await DBProvider.instance.database;
    var queryResult =
        await db.query(tableName, where: 'id = ?', whereArgs: [id]);
    return queryResult.isNotEmpty ? Product.fromMap(queryResult.single) : null;
  }

  Future<List<Product>> query({
    required int companyUnitId,
    required int priceListId,
    String? name,
    String? brandName,
    String? familyName,
  }) async {
    final db = await DBProvider.instance.database;

    var queryResult = await db.query(tableName,
        where: 'companyUnitId = ? AND priceListId = ? AND name LIKE ? '
            'AND ((? = \'\''
            ') OR (brandname = ?)) '
            'AND ((? = \'\''
            ') OR (familyname = ?))',
        whereArgs: [
          companyUnitId,
          priceListId,
          '%$name%',
          brandName ?? '',
          brandName ?? '',
          familyName ?? '',
          familyName ?? ''
        ],
        orderBy: 'name, brandName, familyName');
    return queryResult.isNotEmpty
        ? queryResult.map((e) => Product.fromMap(e)).toList()
        : [];
  }

  Future<void> deleteAll() async {
    final db = await DBProvider.instance.database;
    await db.transaction((txn) async => txn.delete(tableName));
  }

  Future<void> batchInsertNewData(List<GetProductResponse> products) async {
    final db = await DBProvider.instance.database;

    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final product in products) {
        batch.insert(tableName, {
          'companyUnitId': product.companyUnitId,
          'productId': product.productId,
          'priceListId': product.priceListId,
          'name': product.name,
          'brandName': product.brandName,
          'familyName': product.familyName,
          'stock': product.stock,
          'tagPrice': product.tagPrice,
          'discountValue': product.discountValue,
          'discountPercentage': product.discountPercentage
        });
      }
      await batch.commit(noResult: true);
    });
  }

  Future<void> batchUpdateData(
      List<GetProductResponse> products, int companyUnitId) async {
    final db = await DBProvider.instance.database;

    await db.transaction((txn) async {
      final batch = txn.batch();

      batch.delete(tableName,
          where: 'companyUnitId = ? '
              'AND productId NOT IN (${products.map((e) => '\'${e.productId}\'').toSet().join(', ')}) '
              'AND priceListId NOT IN (${products.map((e) => '\'${e.priceListId}\'').toSet().join(', ')})',
          whereArgs: [companyUnitId]);

      for (final p in products) {
        batch.execute(
            'INSERT OR REPLACE INTO $tableName (id, companyUnitId, productId, priceListId, name, brandName, familyName, stock, tagPrice, discountValue, discountPercentage) '
            'VALUES ((SELECT id FROM $tableName WHERE companyUnitId = ? AND productId = ? AND priceListId = ?), ?, ?, ?, ?, ?, ?, ?, ?, ?, ?);',
            [
              p.companyUnitId,
              p.productId,
              p.productId,
              p.companyUnitId,
              p.productId,
              p.priceListId,
              p.name,
              p.brandName,
              p.familyName,
              p.stock,
              p.tagPrice,
              p.discountValue,
              p.discountPercentage,
            ]);
      }
      await batch.commit(noResult: true);
    });
  }
}
