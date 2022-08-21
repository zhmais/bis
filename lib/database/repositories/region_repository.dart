import 'package:bis/apis/app/methods/get_regions.dart';
import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/region.dart';

class RegionRepository {
  RegionRepository._();
  static final RegionRepository instance = RegionRepository._();
  final String tableName = 'region';

  Future<List<Region>> all() async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(tableName, orderBy: 'name');
    return queryResult.isNotEmpty ? queryResult.map((e) => Region.fromMap(e)).toList() : [];
  }

  Future<List<Region>> query(String? query) async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(
      tableName,
      where: 'regionId LIKE ? OR name LIKE ?',
      whereArgs: ['%${query ?? ''}%', '%${query ?? ''}%'],
      orderBy: 'name',
    );
    return queryResult.isNotEmpty ? queryResult.map((e) => Region.fromMap(e)).toList() : [];
  }

  Future<Region?> findById(int id) async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(tableName, where: 'regionId = ?', whereArgs: [id]);
    return queryResult.isNotEmpty ? Region.fromMap(queryResult.first) : null;
  }

  Future<void> batchUpdateData(List<GetRegionResponse> regions) async {
    final db = await DBProvider.instance.database;

    await db.transaction((txn) async {
      final batch = txn.batch();

      batch.delete(tableName);

      for (final r in regions) batch.insert(tableName, {'regionId': r.regionId, 'name': r.name});
      await batch.commit(noResult: true);
    });
  }
}
