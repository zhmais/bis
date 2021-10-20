import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/app_settings.dart';

class AppSettingsRepository {
  AppSettingsRepository._();
  static final AppSettingsRepository instance = AppSettingsRepository._();
  final String table = 'app_settings';

  Future<AppSettings?> get() async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(table);
    return queryResult.isNotEmpty
        ? AppSettings.fromMap(queryResult.single)
        : null;
  }

  Future<void> insert(AppSettings settings) async {
    final db = await DBProvider.instance.database;
    await db.insert(table, settings.toMap());
  }

  Future<void> update(AppSettings settings) async {
    final db = await DBProvider.instance.database;
    await db.update(table, settings.toMap(),
        where: 'id = ?', whereArgs: [settings.id]);
  }

  Future<void> clear() async {
    var appSettings = await get() as AppSettings;
    var clearAppSettings = AppSettings.clearFrom(appSettings);
    await update(clearAppSettings);
  }
}
