import 'package:bis/apis/app/methods/estates.dart';
import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/estate.dart';

class EstateRepository {
  EstateRepository._();
  static final EstateRepository instance = EstateRepository._();
  final String tableName = 'state';

  Future<List<Estate>> all() async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(tableName, orderBy: 'name');
    return queryResult.isNotEmpty
        ? queryResult.map((e) => Estate.fromMap(e)).toList()
        : [];
  }

  Future<Estate?> findByUf(String uf) async {
    final db = await DBProvider.instance.database;
    final queryResult =
        await db.query(tableName, where: 'uf = ?', whereArgs: [uf]);
    return queryResult.isNotEmpty ? Estate.fromMap(queryResult.first) : null;
  }

  Future<void> batchInsertOrUpdate(List<EstateResponse> estates) async {
    final db = await DBProvider.instance.database;
    final batch = db.batch();

    for (var e in estates) {
      final databaseEstate = await findByUf(e.uf);
      if (databaseEstate == null) {
        batch.insert(tableName, {'uf': e.uf, 'name': e.name});
      } else {
        batch.update(tableName, {'name': e.name},
            where: 'uf = ?', whereArgs: [e.uf]);
      }
    }

    batch.commit();
  }
}
