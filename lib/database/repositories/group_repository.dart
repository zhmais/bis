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

  Future<List<Group>> query(String? query) async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(
      tableName,
      where: 'name LIKE ?',
      whereArgs: ['%${query ?? ''}%'],
      orderBy: 'name',
    );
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

      batch.delete(tableName);

      for (final g in groups)
        batch.insert(tableName, {'id': g.id, 'name': g.name});
      await batch.commit(noResult: true);
    });
  }
}
