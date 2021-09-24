import 'package:bis/database/schema.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_migration/sqflite_migration.dart';

class DBProvider {
  DBProvider._();
  static final DBProvider instance = DBProvider._();

  static Database? _database;

  final String databaseName = 'bis.db';

  final config = MigrationConfig(
    initializationScript: Schema.initialScript,
    migrationScripts: Schema.migrations,
  );

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await open();
    return _database!;
  }

  Future<Database> open() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, databaseName);

    return await openDatabaseWithMigration(path, config);
  }
}
