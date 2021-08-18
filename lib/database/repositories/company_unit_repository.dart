import 'package:bis/apis/app/methods/get_company_units.dart';
import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/company_unit.dart';

class CompanyUnitRepository {
  CompanyUnitRepository._();
  static final CompanyUnitRepository instance = CompanyUnitRepository._();
  final String tableName = 'company_unit';

  Future<List<CompanyUnit>> all() async {
    final db = await DBProvider.instance.database;
    var queryResult = await db.query(tableName, orderBy: 'fantasyName');
    return queryResult.isNotEmpty
        ? queryResult.map((e) => CompanyUnit.fromMap(e)).toList()
        : [];
  }

  Future<void> batchUpdateData(
      List<GetCompanyUnitResponse> companyUnits) async {
    final db = await DBProvider.instance.database;

    await db.transaction((txn) async {
      final batch = txn.batch();

      batch.delete(tableName,
          where:
              'id NOT IN (${companyUnits.map((e) => '\'${e.id}\'').join(', ')})');

      for (final u in companyUnits) {
        batch.execute(
            'INSERT OR REPLACE INTO $tableName (id, socialName, fantasyName, document) '
            'VALUES ((SELECT id FROM $tableName WHERE id = ?), ?, ?, ?);',
            [u.id, u.socialName, u.fantasyName, u.document]);
      }
      await batch.commit(noResult: true);
    });
  }
}
