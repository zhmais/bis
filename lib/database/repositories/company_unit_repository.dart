import 'package:bis/apis/app/methods/get_company_units.dart';
import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/company_unit.dart';

class CompanyUnitRepository {
  CompanyUnitRepository._();
  static final CompanyUnitRepository instance = CompanyUnitRepository._();
  final String table = 'company_unit';

  Future<List<CompanyUnit>> all() async {
    final db = await DBProvider.instance.database;
    var queryResult = await db.query(table, orderBy: 'fantasyName');
    return queryResult.isNotEmpty
        ? queryResult.map((e) => CompanyUnit.fromMap(e)).toList()
        : [];
  }

  Future<CompanyUnit?> getSingle() async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(table);
    return queryResult.isNotEmpty
        ? CompanyUnit.fromMap(queryResult.single)
        : null;
  }

  Future<CompanyUnit?> findById(int id) async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(table, where: 'id = ?', whereArgs: [id]);
    return queryResult.isNotEmpty
        ? CompanyUnit.fromMap(queryResult.single)
        : null;
  }

  Future<List<CompanyUnit>> query(
      {int? id, String? socialName, String? fantasyName}) async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(table,
        where: 'id = ? OR socialName LIKE ? OR fantasyName LIKE ?',
        whereArgs: [
          id ?? '',
          '%${socialName ?? ''}%',
          '%${fantasyName ?? ''}%',
        ],
        orderBy: 'fantasyName');

    return queryResult.isNotEmpty
        ? queryResult.map((e) => CompanyUnit.fromMap(e)).toList()
        : [];
  }

  Future<void> batchUpdateData(
      List<GetCompanyUnitResponse> companyUnits) async {
    final db = await DBProvider.instance.database;

    await db.transaction((txn) async {
      final batch = txn.batch();

      batch.delete(table,
          where:
              'id NOT IN (${companyUnits.map((e) => '\'${e.id}\'').toSet().join(', ')})');

      for (final u in companyUnits) {
        batch.execute(
            'INSERT OR REPLACE INTO $table (id, socialName, fantasyName, document, city, uf) '
            'VALUES ((SELECT id FROM $table WHERE id = ?), ?, ?, ?, ?, ?);',
            [u.id, u.socialName, u.fantasyName, u.document, u.city, u.uf]);
      }
      await batch.commit(noResult: true);
    });
  }
}
