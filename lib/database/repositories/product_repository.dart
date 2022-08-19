import 'package:bis/apis/app/app_api.dart';
import 'package:bis/apis/app/methods/get_products.dart';
import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/product.dart';

class ProductRepository {
  ProductRepository._();
  static final ProductRepository instance = ProductRepository._();
  final String tableName = 'product';

  String sql(String grupoDescParc) {
    final String grupoDescRep = AppApi.instance.grupoDescRep;

    var query = "SELECT P.id, P.companyUnitId, P.priceListId, P.productId, P.name, P.brandName, P.familyName, P.stock, ";
    query += "P.tagPrice - (ISNULL(DG.percDesc, 0) * P.tagPrice / 100) AS tagPrice, P.discountValue, ";
    query += "P.discountPercentage, P.maximumDiscountPercentage, P.minimumPrice, P.urlImage1 P.grupoDescProd ";
    query += "FROM product ";
    query += "LEFT JOIN discountsGroups DG ON P.companyUnitId = DG.idEmpresa AND '$grupoDescParc' = DG.grupoDescParc AND P.grupoDescProd = DG.grupoDescProd AND '$grupoDescRep' = DG.grupoDescRep";

    return query;
  }

  Future<List<Product>> all(String grupoDescParc) async {
    final db = await DBProvider.instance.database;
    var query = sql(grupoDescParc) + " ORDER BY name, brandName";

    var queryResult = await db.rawQuery(query);
    return queryResult.isNotEmpty ? queryResult.map((e) => Product.fromMap(e)).toList() : [];
  }

  Future<Product?> findById(int id, String grupoDescParc) async {
    final db = await DBProvider.instance.database;
    var query = sql(grupoDescParc) + " WHERE id = $id";

    var queryResult = await db.rawQuery(query);
    return queryResult.isNotEmpty ? Product.fromMap(queryResult.single) : null;
  }

  Future<Product?> findByProductIdAndPriceListId(String productId, int priceListId, String grupoDescParc) async {
    final db = await DBProvider.instance.database;
    var query = sql(grupoDescParc) + " WHERE id = '$priceListId' AND priceListId = $priceListId ORDER BY name";

    var queryResult = await db.rawQuery(query);
    return queryResult.isNotEmpty ? Product.fromMap(queryResult.single) : null;
  }

  Future<List<Product>> query({
    required int companyUnitId,
    required int priceListId,
    String? productId,
    String? name,
    String? brandName,
    String? familyName,
  }) async {
    final db = await DBProvider.instance.database;

    var queryResult = await db.query(tableName,
        where: '(companyUnitId = ? AND priceListId = ?) AND (productId = ? OR name LIKE ?) '
            'AND ((? = \'\''
            ') OR (brandname = ?)) '
            'AND ((? = \'\''
            ') OR (familyname = ?))',
        whereArgs: [companyUnitId, priceListId, productId ?? '', '%$name%', brandName ?? '', brandName ?? '', familyName ?? '', familyName ?? ''],
        orderBy: 'name, brandName, familyName');
    return queryResult.isNotEmpty ? queryResult.map((e) => Product.fromMap(e)).toList() : [];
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
          'discountPercentage': product.discountPercentage,
          'maximumDiscountPercentage': product.maximumDiscountPercentage,
          'minimumPrice': product.minimumPrice,
          'urlImage1': product.urlImage1,
          'grupoDescProd': product.grupoDescProd,
        });
      }
      await batch.commit(noResult: true);
    });
  }
}
