import 'package:bis/apis/app/methods/get_products.dart';
import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/product.dart';

class ProductRepository {
  ProductRepository._();
  static final ProductRepository instance = ProductRepository._();
  final String tableName = 'product';

  Future<List<Product>> all() async {
    final db = await DBProvider.instance.database;
    var queryResult = await db.query(tableName, orderBy: 'fantasyName');
    return queryResult.isNotEmpty
        ? queryResult.map((e) => Product.fromMap(e)).toList()
        : [];
  }

  Future<void> batchInsert(List<GetProductResponse> products) async {
    final db = await DBProvider.instance.database;

    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final product in products) {
        batch.insert(tableName, {
          'productId': product.productId,
          'companyUnitId': product.companyUnitId,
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
}
