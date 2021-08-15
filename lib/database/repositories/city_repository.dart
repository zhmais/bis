import 'package:bis/apis/app/methods/cities.dart';
import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/city.dart';

class CityRepository {
  CityRepository._();
  static final CityRepository instance = CityRepository._();
  final String tableName = 'city';

  Future<City?> findById(int id) async {
    final db = await DBProvider.instance.database;
    final queryResult =
        await db.query(tableName, where: 'id = ?', whereArgs: [id]);
    return queryResult.isNotEmpty ? City.fromMap(queryResult.first) : null;
  }

  Future<List<City>> findByUf(String uf) async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(tableName,
        where: 'uf = ?', whereArgs: [uf], orderBy: 'name');
    return queryResult.isNotEmpty
        ? queryResult.map((e) => City.fromMap(e)).toList()
        : [];
  }

  Future<void> batchInsertOrUpdate(List<CityResponse> cities) async {
    final db = await DBProvider.instance.database;
    final batch = db.batch();

    for (var c in cities) {
      final databaseCity = await findById(c.id);
      if (databaseCity == null) {
        batch.insert(tableName, {'id': c.id, 'name': c.name, 'uf': c.uf});
      } else {
        batch.update(tableName, {'name': c.name, 'uf': c.uf},
            where: 'id = ?', whereArgs: [c.id]);
      }
    }

    batch.commit();
  }
}
