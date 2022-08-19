import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/discountsGroups.dart';

class DiscountsGroupsRepository {
  DiscountsGroupsRepository._();
  static final DiscountsGroupsRepository instance = DiscountsGroupsRepository._();
  final String table = 'discountsGroups';

  Future<List<DiscountsGroups>> all() async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(table, orderBy: 'grupoDescParc');
    return queryResult.isNotEmpty ? queryResult.map((e) => DiscountsGroups.fromMap(e)).toList() : [];
  }

  Future<List<DiscountsGroups>> query({required String grupoDescParc, required String grupoDescProd, required String grupoDescRep}) async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(
      table,
      where: 'grupoDescParc = ? AND grupoDescProd = ? AND grupoDescRep',
      whereArgs: ['$grupoDescParc', '$grupoDescProd', '$grupoDescRep'],
      orderBy: 'grupoDescParc',
    );
    return queryResult.isNotEmpty ? queryResult.map((e) => DiscountsGroups.fromMap(e)).toList() : [];
  }

  Future<void> insert(List<dynamic>? discounts) async {
    final db = await DBProvider.instance.database;

    if (discounts != null) {
      await db.transaction((txn) async {
        final batch = txn.batch();
        for (final discount in discounts) {
          batch.insert(table, {
            'idEmpresa': discount.idEmpresa,
            'grupoDescParc': discount.grupoDescParc,
            'grupoDescProd': discount.grupoDescProd,
            'grupoDescRep': discount.grupoDescRep,
            'percDesc': discount.percDesc,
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
