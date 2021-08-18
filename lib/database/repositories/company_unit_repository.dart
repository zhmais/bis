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

  Future<void> batchInsert(List<GetCompanyUnitResponse> units) async {
    final db = await DBProvider.instance.database;

    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final unit in units) {
        batch.insert(tableName, {
          'id': unit.id,
          'socialName': unit.socialName,
          'fantasyName': unit.fantasyName,
          'document': unit.document
        });
      }
      await batch.commit(noResult: true);
    });
  }
}
