import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/representatives.dart';

class RepresentativesRepository {
  RepresentativesRepository._();
  static final RepresentativesRepository instance = RepresentativesRepository._();
  final String table = 'representatives';

  Future<List<Representatives>> all() async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(table, orderBy: 'name');
    return queryResult.isNotEmpty ? queryResult.map((e) => Representatives.fromMap(e)).toList() : [];
  }

  Future<List<Representatives>> query(String? query) async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(
      table,
      where: 'idRep LIKE ? OR name LIKE ?',
      whereArgs: ['%${query ?? ''}%', '%${query ?? ''}%'],
      orderBy: 'name',
    );
    return queryResult.isNotEmpty ? queryResult.map((e) => Representatives.fromMap(e)).toList() : [];
  }

  Future<Representatives?> findById(int representativeId) async {
    final db = await DBProvider.instance.database;
    var queryResult = await db.query(table, where: 'idRep = ?', whereArgs: [representativeId]);
    return queryResult.isNotEmpty ? Representatives.fromMap(queryResult.first) : null;
  }

  Future<void> insert(List<dynamic>? representantives) async {
    final db = await DBProvider.instance.database;

    if (representantives != null) {
      await db.transaction((txn) async {
        final batch = txn.batch();
        for (final representantive in representantives) {
          batch.insert(table, {
            'idRep': representantive.idRep,
            'name': representantive.nameRep,
          });
        }
        await batch.commit(noResult: true);
      });
    }
  }

  Future<void> delete() async {
    final db = await DBProvider.instance.database;
    await db.delete(table);
  }
}
