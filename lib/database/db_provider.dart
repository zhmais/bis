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
        await db.execute('CREATE TABLE company_unit ('
            'id INTEGER PRIMARY KEY,'
            'socialName TEXT,'
            'fantasyName TEXT,'
            'document TEXT);');

        await db.execute('CREATE TABLE price_list ('
            'id INTEGER PRIMARY KEY,'
            'companyUnitId INTEGER,'
            'priceListId INTEGER,'
            'representativeId INTEGER,'
            'name TEXT);');

        await db.execute('CREATE TABLE payment_term ('
            'id INTEGER PRIMARY KEY,'
            'companyUnitId INTEGER,'
            'paymentTermId INTEGER,'
            'name TEXT,'
            'discountPercentage REAL,'
            'mediumTerm INTEGER);');

        await db.execute('CREATE TABLE product_family ('
            'id INTEGER PRIMARY KEY,'
            'companyUnitId INTEGER,'
            'productFamilyId INTEGER,'
            'name TEXT);');

        await db.execute('CREATE TABLE product_brand ('
            'id INTEGER PRIMARY KEY,'
            'companyUnitId INTEGER,'
            'productBrandId INTEGER,'
            'name TEXT);');

        await db.execute('CREATE TABLE product ('
            'id INTEGER PRIMARY KEY,'
            'companyUnitId INTEGER,'
            'priceListId INTEGER,'
            'productId INTEGER,'
            'name TEXT,'
            'brandName TEXT,'
            'familyName TEXT,'
            'stock REAL,'
            'tagPrice REAL,'
            'discountValue REAL,'
            'discountPercentage REAL);');

        await db.execute('CREATE TABLE estate ('
            'id INTEGER PRIMARY KEY,'
            'uf TEXT,'
            'name TEXT);');

        await db.execute('CREATE TABLE city ('
            'id INTEGER PRIMARY KEY,'
            'name TEXT,'
            'uf TEXT);');

        await db.execute('CREATE TABLE \'group\' ('
            'id INTEGER PRIMARY KEY,'
            'name TEXT);');

        await db.execute('CREATE TABLE region ('
            'id INTEGER PRIMARY KEY,'
            'name TEXT);');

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
            'synced NUMERIC);');

        // Order
        await db.execute('CREATE TABLE \'order\' ('
            'id INTEGER PRIMARY KEY,'
            'companyUnitId INTEGER,'
            'representativeId INTEGER,'
            'representativeOrderId INTEGER,'
            'customerId INTEGER,'
            'customerFantasyName TEXT,'
            'userId INTEGER,'
            'priceListId INTEGER,'
            'paymentTermId INTEGER,'
            'paymentTermName TEXT,'
            'discountValue REAL,'
            'discountPercentage REAL,'
            'note TEXT,'
            'itensCount INTEGER,'
            'total REAL,'
            'draft NUMERIC,'
            'synced NUMERIC);');

        await db.execute('CREATE TABLE order_item ('
            'id INTEGER PRIMARY KEY,'
            'orderId INTEGER,'
            'productId INTEGER,'
            'productName TEXT,'
            'brandName TEXT,'
            'familyName TEXT,'
            'quantity REAL,'
            'tagPrice REAL,'
            'discountValue REAL,'
            'salePrice REAL);');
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
