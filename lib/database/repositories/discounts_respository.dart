import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/discounts.dart';

class DiscountsRepository {
  DiscountsRepository._();
  static final DiscountsRepository instance = DiscountsRepository._();
  final String table = 'discounts';

  Future<List<Discounts>> all() async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(table, orderBy: 'minValue');
    return queryResult.isNotEmpty ? queryResult.map((e) => Discounts.fromMap(e)).toList() : [];
  }

  Future<List<Discounts>> query(String? query) async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(
      table,
      where: 'minValue >= ? AND maxValue <= ?',
      whereArgs: ['%${query ?? ''}%', '%${query ?? ''}%'],
      orderBy: 'name',
    );
    return queryResult.isNotEmpty ? queryResult.map((e) => Discounts.fromMap(e)).toList() : [];
  }

  Future<void> insert(List<dynamic>? discounts) async {
    final db = await DBProvider.instance.database;

    if (discounts != null) {
      await db.transaction((txn) async {
        final batch = txn.batch();
        for (final discount in discounts) {
          batch.insert(table, {
            'minValue': discount.minValue,
            'maxValue': discount.maxValue,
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
