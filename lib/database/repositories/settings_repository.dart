import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/settings.dart';

class SettingsRepository {
  SettingsRepository._();
  static final SettingsRepository instance = SettingsRepository._();
  final String table = 'settings';

  Future<Settings?> get() async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(table);
    return queryResult.isNotEmpty ? Settings.fromMap(queryResult.first) : null;
  }

  Future<void> insertOrUpdate(Settings settings) async {
    final db = await DBProvider.instance.database;

    final queryResult = await db.query(table);
    if (queryResult.isNotEmpty) await remove();

    await db.insert(table, settings.toMap());
  }

  Future<void> remove() async {
    final db = await DBProvider.instance.database;
    await db.delete(table);
  }
}
