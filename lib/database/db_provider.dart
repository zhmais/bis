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
    initializationScript: Schema.initializationScript,
    migrationScripts: Schema.migrationScripts,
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

  Future<void> clearData() async {
    final db = await instance.database;
    db.delete('company_unit');
    db.delete('price_list');
    db.delete('payment_term');
    db.delete('product_family');
    db.delete('product_brand');
    db.delete('product');
    db.delete('estate');
    db.delete('city');
    db.delete('\'group\'');
    db.delete('region');
    db.delete('customer');
    //db.delete('\'order\'');
    //db.delete('order_item');
  }
}
