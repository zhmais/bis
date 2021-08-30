import 'package:bis/apis/app/methods/get_estates.dart';
import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/estate.dart';

class EstateRepository {
  EstateRepository._();
  static final EstateRepository instance = EstateRepository._();
  final String tableName = 'estate';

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

  Future<void> batchUpdateData(List<GetEstateResponse> estates) async {
    final db = await DBProvider.instance.database;

    await db.transaction((txn) async {
      final batch = txn.batch();

      batch.delete(tableName,
          where:
              'uf NOT IN (${estates.map((e) => '\'${e.uf}\'').toSet().join(', ')})');

      for (final e in estates) {
        batch.execute(
            'INSERT OR REPLACE INTO $tableName (id, uf, name) '
            'VALUES ((SELECT id FROM $tableName WHERE uf = ?), ?, ?);',
            [e.uf, e.uf, e.name]);
      }
      await batch.commit(noResult: true);
    });
  }
}
