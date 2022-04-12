class Schema {
  static final List<String> initializationScript = [
    '''
    CREATE TABLE settings (
      host TEXT,
      port TEXT);
    ''',
    '''
    CREATE TABLE company_unit (
      id INTEGER PRIMARY KEY,
      socialName TEXT,
      fantasyName TEXT,
      document TEXT);
    ''',
    '''
    CREATE TABLE price_list (
      id INTEGER PRIMARY KEY,
      companyUnitId INTEGER,
      priceListId INTEGER,
      representativeId INTEGER,
      name TEXT);
    ''',
    '''CREATE TABLE payment_term (
      id INTEGER PRIMARY KEY,
      companyUnitId INTEGER,
      paymentTermId INTEGER,
      name TEXT,
      discountPercentage REAL,
      mediumTerm INTEGER);
    ''',
    '''
    CREATE TABLE product_family (
      id INTEGER PRIMARY KEY,
      companyUnitId INTEGER,
      productFamilyId INTEGER,
      name TEXT);
    ''',
    '''
    CREATE TABLE product_brand (
      id INTEGER PRIMARY KEY,
      companyUnitId INTEGER,
      productBrandId INTEGER,
      name TEXT);
    ''',
    '''
    CREATE TABLE product (
      id INTEGER PRIMARY KEY,
      companyUnitId INTEGER,
      priceListId INTEGER,
      productId INTEGER,
      name TEXT,
      brandName TEXT,
      familyName TEXT,
      stock REAL,
      tagPrice REAL,
      discountValue REAL,
      discountPercentage REAL);
    ''',
    '''
    CREATE TABLE estate (
      id INTEGER PRIMARY KEY,
      uf TEXT,
      name TEXT);
    ''',
    '''
    CREATE TABLE city (
      id INTEGER PRIMARY KEY,
      name TEXT,
      uf TEXT);
    ''',
    '''
    CREATE TABLE \'group\' (
      id INTEGER PRIMARY KEY,
      name TEXT);
    ''',
    '''
    CREATE TABLE region (
      id INTEGER PRIMARY KEY,
      name TEXT);
    ''',
    '''
    CREATE TABLE customer (
      id INTEGER PRIMARY KEY,
      customerId INTEGER,
      socialName TEXT,
      fantasyName TEXT,
      document TEXT,
      zipCode TEXT,
      address TEXT,
      addressNumber TEXT,
      addressComplement TEXT,
      neighborhood TEXT,
      cityId INTEGER,
      cityName TEXT,
      uf TEXT,
      groupId INTEGER,
      regionId INTEGER,
      representativeId INTEGER,
      note TEXT,
      synced NUMERIC);
    ''',
    '''
    CREATE TABLE \'order\' (
      id INTEGER PRIMARY KEY,
      companyUnitId INTEGER,
      representativeId INTEGER,
      representativeOrderId INTEGER,
      customerId INTEGER,
      customerFantasyName TEXT,
      userId INTEGER,
      priceListId INTEGER,
      paymentTermId INTEGER,
      paymentTermName TEXT,
      discountValue REAL,
      discountPercentage REAL,
      note TEXT,
      itensCount INTEGER,
      total REAL,
      draft NUMERIC,
      synced NUMERIC);
    ''',
    '''
    CREATE TABLE order_item (
      id INTEGER PRIMARY KEY,
      orderId INTEGER,
      productId INTEGER,
      productName TEXT,
      brandName TEXT,
      familyName TEXT,
      quantity REAL,
      tagPrice REAL,
      discountValue REAL,
      salePrice REAL);
    '''
  ];

  static final List<String> migrationScripts = [
    'ALTER TABLE company_unit ADD uf TEXT;',
    'ALTER TABLE company_unit ADD city TEXT;',
    'ALTER TABLE customer ADD estateRegistration TEXT;',
    'ALTER TABLE customer ADD phone TEXT;',
    'ALTER TABLE customer ADD email TEXT;',
    'ALTER TABLE \'order\' ADD type TEXT;',
    'ALTER TABLE \'order\' ADD dateCreated NUMERIC;',
    '''
    CREATE TABLE app_settings (
      id TEXT PRIMARY KEY,
      port TEXT,
      host TEXT,
      loggedIn NUMERIC,
      token TEXT,
      representativeId INTEGER,
      representativeName TEXT,
      orderMinimunValue REAL,
      orderNoteRequired NUMERIC,
      rejectOutOfStockSale NUMERIC,
      orderShareOption TEXT,
      quantityDecimals NUMERIC,
      isSingleCompany NUMERIC);
    ''',
    'ALTER TABLE payment_term ADD maximumDiscountPercentage REAL;',
    'ALTER TABLE product ADD maximumDiscountPercentage REAL;',
    'ALTER TABLE product ADD minimumPrice REAL;',
    'ALTER TABLE app_settings ADD paymentTermDiscountType TEXT;',
    'ALTER TABLE customer ADD priceListCode INTEGER;',
    'ALTER TABLE app_settings ADD defaultPriceListCode INTEGER;',
    '''
    CREATE TABLE customer_price_list (
      companyUnitId INTEGER,
      representativeId INTEGER,
      customerId INTEGER,
      code INTEGER);
    ''',
    'ALTER TABLE price_list ADD code INTEGER;',
    '''
     CREATE TABLE customer_payment_term (
       representativeId INTEGER,
       customerId INTEGER,
       paymentTermId INTEGER);
     ''',
    'ALTER TABLE \'order\' ADD typeName TEXT;',
    'ALTER TABLE \'order\' ADD companyUnitName TEXT;',
    'ALTER TABLE \'order\' ADD priceListCode TEXT;',
    'ALTER TABLE \'order\' ADD priceListName TEXT;',
    'ALTER TABLE city ADD idIbge TEXT;',
    'ALTER TABLE \'order\' ADD photo01 TEXT;',
    'ALTER TABLE \'order\' ADD photo02 TEXT;',
  ];
}
