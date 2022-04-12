import 'package:bis/apis/app/methods/get_cities.dart';
import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/city.dart';

class CityRepository {
  CityRepository._();
  static final CityRepository instance = CityRepository._();
  final String table = 'city';

  Future<City?> findById(int id) async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(table, where: 'id = ?', whereArgs: [id]);
    return queryResult.isNotEmpty ? City.fromMap(queryResult.first) : null;
  }

  Future<City?> findByIbge(String id) async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(table, where: 'idIbge = ?', whereArgs: [id]);
    return queryResult.isNotEmpty ? City.fromMap(queryResult.first) : null;
  }

  Future<List<City>> findByUf(String uf) async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(table, where: 'uf = ?', whereArgs: [uf], orderBy: 'name');
    return queryResult.isNotEmpty ? queryResult.map((e) => City.fromMap(e)).toList() : [];
  }

  Future<List<City>> query(String uf, String query) async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(table,
        where: 'uf LIKE ? AND (id LIKE ? OR name LIKE ?)',
        whereArgs: [
          '%$uf%',
          '%$query%',
          '%$query%',
        ],
        orderBy: 'name');
    return queryResult.isNotEmpty ? queryResult.map((e) => City.fromMap(e)).toList() : [];
  }

  Future<void> batchUpdateData(List<GetCityResponse> cities) async {
    final db = await DBProvider.instance.database;

    await db.transaction((txn) async {
      final batch = txn.batch();

      // batch.delete(tableName,
      //     where:
      //         'id NOT IN (${cities.map((e) => '\'${e.id}\'').toSet().join(', ')})');

      // for (final c in cities) {
      //   batch.execute(
      //       'INSERT OR REPLACE INTO $tableName (id, name, uf) '
      //       'VALUES ((SELECT id FROM $tableName WHERE id = ?), ?, ?);',
      //       [c.id, c.name, c.uf]);
      // }

      batch.delete(table);

      for (final city in cities) {
        batch.insert(table, {
          'id': city.id,
          'name': city.name,
          'uf': city.uf,
          'idIbge': city.idIbge,
        });
      }

      await batch.commit(noResult: true);
    });
  }
}
