import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/representatives.dart';

class RepresentativesRepository {
  RepresentativesRepository._();
  static final RepresentativesRepository instance = RepresentativesRepository._();
  final String table = 'representatives';

  Future<List<Representatives?>> get() async {
    final db = await DBProvider.instance.database;
    List<Map<String, dynamic>> result = await db.query(table);
    return result.isNotEmpty ? result.map((e) => Representatives.fromMap(e)).toList() : [];
  }

  Future<void> insert(List<dynamic>? representantives) async {
    final db = await DBProvider.instance.database;

    if (representantives != null) {
      await db.transaction((txn) async {
        final batch = txn.batch();
        for (final representantive in representantives) {
          batch.insert(table, {
            'id': representantive.idRep,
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
