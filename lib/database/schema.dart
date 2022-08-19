class Schema {
  static final List<String> initializationScript = [
    "CREATE TABLE 'app_settings' (id TEXT PRIMARY KEY, port TEXT, host TEXT, loggedIn NUMERIC, token TEXT, representativeId INTEGER, representativeName TEXT, orderMinimunValue REAL, orderNoteRequired NUMERIC, rejectOutOfStockSale NUMERIC, orderShareOption TEXT, quantityDecimals NUMERIC, isSingleCompany NUMERIC, paymentTermDiscountType TEXT, defaultPriceListCode INTEGER);",
    "CREATE TABLE 'city' (id INTEGER PRIMARY KEY, name TEXT, uf TEXT, idIbge TEXT);",
    "CREATE TABLE 'company_unit' (id INTEGER PRIMARY KEY, socialName TEXT, fantasyName TEXT, document TEXT, uf TEXT, city TEXT);",
    "CREATE TABLE 'customer' (id INTEGER PRIMARY KEY, customerId INTEGER, socialName TEXT, fantasyName TEXT, document TEXT, zipCode TEXT, address TEXT, addressNumber TEXT, addressComplement TEXT, neighborhood TEXT, cityId INTEGER, cityName TEXT, uf TEXT, groupId INTEGER, regionId INTEGER, representativeId INTEGER, note TEXT, synced NUMERIC, estateRegistration TEXT, phone TEXT, email TEXT, priceListCode INTEGER, quantTitlesDelay INTEGER, quantTitlesAlert INTEGER);",
    "CREATE TABLE 'customer_payment_term' (representativeId INTEGER, customerId INTEGER, paymentTermId INTEGER);",
    "CREATE TABLE 'customer_price_list' (companyUnitId INTEGER, representativeId INTEGER, customerId INTEGER, code INTEGER);",
    "CREATE TABLE 'discounts' (minValue REAL, maxValue REAL, percDesc REAL);",
    "CREATE TABLE 'estate' (id INTEGER PRIMARY KEY, uf TEXT, name TEXT);",
    "CREATE TABLE 'group' (id INTEGER PRIMARY KEY, name TEXT);",
    "CREATE TABLE 'order' (id INTEGER PRIMARY KEY, companyUnitId INTEGER, representativeId INTEGER, representativeOrderId INTEGER, customerId INTEGER, customerFantasyName TEXT, userId INTEGER, priceListId INTEGER, paymentTermId INTEGER, paymentTermName TEXT,  discountValue REAL, discountPercentage REAL, note TEXT, itensCount INTEGER, total REAL, draft NUMERIC, synced NUMERIC, type TEXT, dateCreated NUMERIC, typeName TEXT, companyUnitName TEXT, priceListCode TEXT, priceListName TEXT, photo01 TEXT, photo02 TEXT, customerOrderId TEXT, noteInvoice TEXT, discountGeneralValue REAL, discountGeneralPercentage REAL);",
    "CREATE TABLE 'order_item' (id INTEGER PRIMARY KEY, orderId INTEGER, productId INTEGER, productName TEXT, brandName TEXT, familyName TEXT, quantity REAL, tagPrice REAL, discountValue REAL, salePrice REAL);",
    "CREATE TABLE 'payment_term' (id INTEGER PRIMARY KEY, companyUnitId INTEGER, paymentTermId INTEGER, name TEXT, discountPercentage REAL, mediumTerm INTEGER, maximumDiscountPercentage REAL);",
    "CREATE TABLE 'price_list' (id INTEGER PRIMARY KEY, companyUnitId INTEGER, priceListId INTEGER, representativeId INTEGER, name TEXT, code INTEGER);",
    "CREATE TABLE 'product' (id INTEGER PRIMARY KEY, companyUnitId INTEGER, priceListId INTEGER, productId INTEGER, name TEXT, brandName TEXT, familyName TEXT, stock REAL, tagPrice REAL, discountValue REAL, discountPercentage REAL, maximumDiscountPercentage REAL, minimumPrice REAL, urlImage1 TEXT);",
    "CREATE TABLE 'product_brand' (id INTEGER PRIMARY KEY, productBrandId INTEGER, name TEXT);",
    "CREATE TABLE 'product_family' (id INTEGER PRIMARY KEY, productFamilyId INTEGER, name TEXT);",
    "CREATE TABLE 'region' (id INTEGER PRIMARY KEY, name TEXT);",
    "CREATE TABLE 'representatives' (id INTEGER PRIMARY KEY, name TEXT);",
    "CREATE TABLE 'settings' (host TEXT, port TEXT);",
  ];

  static final List<String> migrationScripts = [
    "ALTER TABLE 'app_settings' ADD grupoDescRep TEXT",
    "ALTER TABLE 'customer' ADD grupoDescParc TEXT",
    "ALTER TABLE 'customer' ADD grupoCondicao TEXT",
    "ALTER TABLE 'product' ADD grupoDescProd TEXT",
    "ALTER TABLE 'payment_term' ADD grupoCondicao TEXT",
    "ALTER TABLE 'product' ALTER COLUMN productId TEXT",
    "ALTER TABLE 'product' ALTER COLUMN id TEXT",
    "ALTER TABLE 'order_item' ALTER COLUMN productId TEXT",
    "CREATE TABLE 'discountsGroups' (idEmpresa INTEGER, grupoDescParc TEXT, grupoDescProd TEXT, grupoDescRep TEXT, percDesc REAL);",
  ];
}
