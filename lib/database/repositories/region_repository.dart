import 'package:bis/apis/app/methods/regions.dart';
import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/region.dart';

class RegionRepository {
  RegionRepository._();
  static final RegionRepository instance = RegionRepository._();
  final String tableName = 'region';

  Future<List<Region>> all() async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(tableName, orderBy: 'name');
    return queryResult.isNotEmpty
        ? queryResult.map((e) => Region.fromMap(e)).toList()
        : [];
  }

  Future<Region?> findById(int id) async {
    final db = await DBProvider.instance.database;
    final queryResult =
        await db.query(tableName, where: 'id = ?', whereArgs: [id]);
    return queryResult.isNotEmpty ? Region.fromMap(queryResult.first) : null;
  }

  Future<void> batchInsertOrUpdate(List<RegionResponse> regions) async {
    final db = await DBProvider.instance.database;
    final batch = db.batch();

    for (var r in regions) {
      final databaseRegion = await findById(r.id);
      if (databaseRegion == null) {
        batch.insert(tableName, {'id': r.id, 'name': r.name});
      } else {
        batch.update(tableName, {'name': r.name},
            where: 'id = ?', whereArgs: [r.id]);
      }
    }

    batch.commit();
  }
}
