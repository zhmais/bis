import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/state.dart';

class StateRepository {
  final String tableName = 'state';

  Future<int> create(State state) async {
    final db = await DBProvider.instance.database;
    return await db.insert(tableName, state.toMap());
  }

  Future<List<State>> all() async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(tableName, orderBy: 'name');
    return queryResult.isNotEmpty
        ? queryResult.map((e) => State.fromMap(e)).toList()
        : [];
  }
}
