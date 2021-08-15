import 'package:bis/apis/app/methods/groups.dart';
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

  Future<void> batchInsertOrUpdate(List<GroupResponse> groups) async {
    final db = await DBProvider.instance.database;
    final batch = db.batch();

    for (var g in groups) {
      final databaseGroup = await findById(g.id);
      if (databaseGroup == null) {
        batch.insert(tableName, {'id': g.id, 'name': g.name});
      } else {
        batch.update(tableName, {'name': g.name},
            where: 'id = ?', whereArgs: [g.id]);
      }
    }

    batch.commit();
  }
}
