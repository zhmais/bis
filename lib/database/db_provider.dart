import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DBProvider {
  DBProvider._();
  static final DBProvider instance = DBProvider._();

  static Database? _database;

  final String databaseName = 'bis.db';

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await initDatabase();
    return _database!;
  }

  Future<Database> initDatabase() async {
    final documentsDir = await getApplicationDocumentsDirectory();
    final path = join(documentsDir.path, databaseName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute('CREATE TABLE state ('
            'id INTEGER PRIMARY KEY,'
            'uf TEXT,'
            'name TEXT)');

        await db.execute('CREATE TABLE city ('
            'id INTEGER PRIMARY KEY,'
            'name TEXT,'
            'uf TEXT)');

        await db.execute('CREATE TABLE \'group\' ('
            'id INTEGER PRIMARY KEY,'
            'name TEXT)');

        await db.execute('CREATE TABLE region ('
            'id INTEGER PRIMARY KEY,'
            'name TEXT)');

        await db.execute('CREATE TABLE customer ('
            'id INTEGER PRIMARY KEY,'
            'customerId INTEGER,'
            'socialName TEXT,'
            'fantasyName TEXT,'
            'document TEXT,'
            'zipCode TEXT,'
            'address TEXT,'
            'addressNumber TEXT,'
            'addressComplement TEXT,'
            'neighborhood TEXT,'
            'cityId INTEGER,'
            'groupId INTEGER,'
            'regionId INTEGER,'
            'representativeId INTEGER,'
            'note TEXT,'
            'synced NUMERIC)');
      },
      onOpen: (db) {},
    );
  }

  Future<void> wipeDatabase() async {
    final documentsDir = await getApplicationDocumentsDirectory();
    final path = join(documentsDir.path, databaseName);
    await deleteDatabase(path);
  }
}
