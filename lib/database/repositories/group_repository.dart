import 'package:bis/apis/app/methods/get_groups.dart';
import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/group.dart';

class GroupRepository {
  GroupRepository._();
  static final GroupRepository instance = GroupRepository._();
  final String tableName = 'group';

  Future<List<Group>> all() async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(tableName, orderBy: 'name');
    return queryResult.isNotEmpty
        ? queryResult.map((e) => Group.fromMap(e)).toList()
        : [];
  }

  Future<Group?> findById(int id) async {
    final db = await DBProvider.instance.database;
    final queryResult =
        await db.query(tableName, where: 'id = ?', whereArgs: [id]);
    return queryResult.isNotEmpty ? Group.fromMap(queryResult.first) : null;
  }

  Future<void> batchUpdateData(List<GetGroupResponse> groups) async {
    final db = await DBProvider.instance.database;

    await db.transaction((txn) async {
      final batch = txn.batch();

      batch.delete(tableName,
          where:
              'id NOT IN (${groups.map((e) => '\'${e.id}\'').toSet().join(', ')})');

      for (final g in groups) {
        batch.execute(
            'INSERT OR REPLACE INTO \'$tableName\' (id, name) '
            'VALUES ((SELECT id FROM \'$tableName\' WHERE id = ?), ?);',
            [g.id, g.name]);
      }
      await batch.commit(noResult: true);
    });
  }
}
