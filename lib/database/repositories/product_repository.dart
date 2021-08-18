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
    final batch = db.batch();

    var count = 0;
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

      count++;
      if (count % 10000 == 0) {
        batch.commit();
      }
    }

    batch.commit();
  }
}
