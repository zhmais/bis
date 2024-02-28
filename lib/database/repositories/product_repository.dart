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

    var query = "SELECT DISTINCT P.companyUnitId, P.priceListId, P.productId, P.barCode, P.name, P.brandName, P.familyName, P.stock, DG.percDesc,";
    query += " P.tagPrice - ROUND((IFNULL(DG.percDesc, 0) * P.tagPrice / 100), 2) AS tagPrice, P.discountValue,";
    query += " P.discountPercentage, P.maximumDiscountPercentage, P.minimumPrice - ROUND((IFNULL(DG.percDesc, 0) * P.minimumPrice / 100), 2) AS minimumPrice,";
    query += " P.urlImage1, P.grupoDescProd";
    query += " FROM product P";
    query += " LEFT JOIN discountsGroups DG ON P.companyUnitId = DG.idEmpresa AND '$grupoDescParc' = DG.grupoDescParc AND P.grupoDescProd = DG.grupoDescProd AND '$grupoDescRep' = DG.grupoDescRep";

    return query;
  }

  Future<List<Product>> all(int idEmpresa, String grupoDescParc) async {
    final db = await DBProvider.instance.database;
    var query = sql(grupoDescParc) + " WHERE P.companyUnitId = $idEmpresa AND ORDER BY name, brandName";

    var queryResult = await db.rawQuery(query);
    return queryResult.isNotEmpty ? queryResult.map((e) => Product.fromMap(e)).toList() : [];
  }

  Future<Product?> findById(int idEmpresa, String idProduto, String grupoDescParc) async {
    final db = await DBProvider.instance.database;
    var query = sql(grupoDescParc) + " WHERE P.companyUnitId = $idEmpresa AND P.productId = '$idProduto' LIMIT 1;";

    var queryResult = await db.rawQuery(query);
    return queryResult.isNotEmpty ? Product.fromMap(queryResult.single) : null;
  }

  Future<Product?> findByProductIdAndPriceListId(int idEmpresa, String productId, int priceListId, String grupoDescParc) async {
    final db = await DBProvider.instance.database;
    var query = sql(grupoDescParc) + " WHERE P.companyUnitId = $idEmpresa AND P.productId = '$productId' AND P.priceListId = $priceListId  ORDER BY name LIMIT 1;";

    var queryResult = await db.rawQuery(query);
    return queryResult.isNotEmpty ? Product.fromMap(queryResult.single) : null;
  }

  Future<List<Product>> query({
    required int companyUnitId,
    required int priceListId,
    String? productId,
    String? barCode,
    String? productName,
    String? brandName,
    String? familyName,
    required String grupoDescParc,
  }) async {
    final db = await DBProvider.instance.database;

    var query = sql(grupoDescParc);
    query += " WHERE P.companyUnitId = $companyUnitId ";
    query += " AND P.priceListId = $priceListId ";
    query += " AND (P.productId = '${productId ?? ''}' OR P.name LIKE '%${productName ?? ''}%' OR P.barCode LIKE '%${barCode ?? ''}%')";
    query += " AND P.brandName LIKE '%${brandName ?? ''}%'";
    query += " AND P.familyName LIKE '%${familyName ?? ''}%'";
    query += " ORDER BY name, brandName, familyName";

    var queryResult = await db.rawQuery(query);
    List<Product> products = queryResult.isNotEmpty ? queryResult.map((e) => Product.fromMap(e)).toList() : [];
    return products;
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
          'barCode': product.barCode,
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
