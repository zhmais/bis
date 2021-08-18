import 'package:bis/apis/app/app_api.dart';
import 'package:bis/apis/app/methods/get_products.dart';
import 'package:bis/database/repositories/city_repository.dart';
import 'package:bis/database/repositories/company_unit_repository.dart';
import 'package:bis/database/repositories/customer_repository.dart';
import 'package:bis/database/repositories/group_repository.dart';
import 'package:bis/database/repositories/payment_term_repository.dart';
import 'package:bis/database/repositories/price_list_repository.dart';
import 'package:bis/database/repositories/product_brand_repository.dart';
import 'package:bis/database/repositories/product_family_repository.dart';
import 'package:bis/database/repositories/product_repository.dart';
import 'package:bis/database/repositories/region_repository.dart';
import 'package:bis/database/repositories/estate_repository.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CacheController {
  final String _estatesLastUpdatedAtKey = 'states_last_updated_at';
  final Duration _estateUpdateCacheDuration = Duration(days: 365); // ~ one year

  final String _citiesLastUpdatedAtKey = 'cities_last_updated_at';
  final Duration _citiesUpdateCacheDuration =
      Duration(days: 90); // ~ three months

  final String _groupsLastUpdatedAtKey = 'groups_last_updated_at';
  final Duration _groupsUpdateCacheDuration = Duration(days: 7); // once a week

  final String _regionsLastUpdatedAtKey = 'regions_last_updated_at';
  final Duration _regionsUpdateCacheDuration = Duration(days: 7); // once a week

  final String _companyUnitsLastUpdatedAtKey = 'company_units_last_updated_at';
  final Duration _companyUnitsUpdateCacheDuration =
      Duration(days: 7); // once a week

  final String _priceListLastUpdatedAtKey = 'price_list_last_updated_at';
  final Duration _priceListUpdateCacheDuration = Duration(hours: 24); // daily

  final String _paymentTermLastUpdatedAtKey = 'payment_term_last_updated_at';
  final Duration _paymentTermUpdateCacheDuration = Duration(hours: 24); // daily

  final String _productFamilyLastUpdatedAtKey =
      'product_family_last_updated_at';
  final Duration _productFamilyUpdateCacheDuration =
      Duration(hours: 24); // daily

  final String _productBrandLastUpdatedAtKey = 'product_brand_last_updated_at';
  final Duration _productBrandUpdateCacheDuration =
      Duration(hours: 24); // daily

  final String _productsLastUpdatedAtKey = 'products_last_updated_at';
  final Duration _productsUpdateCacheDuration = Duration(hours: 24); // daily

  final String _customersLastUpdatedAtKey = 'customers_last_updated_at';
  final Duration _customersUpdateCacheDuration =
      Duration(hours: 12); // twice a day

  bool? _isFirstRun;

  Future<void> updateCache() async {
    final instance = await SharedPreferences.getInstance();
    if (!instance.containsKey('user')) {
      return;
    }

    final timeStarted = DateTime.now();

    await _updateStates();
    await _updateCities();
    await _updateGroups();
    await _updateRegions();
    await _updateCustomers();
    await _updateCompanyUnits();
    await _updatePriceLists();
    await _updatePaymentTerms();
    await _updateProductFamilies();
    await _updateProductBrands();
    await _updateProducts();

    final timeFinished = DateTime.now();
    final difference = timeFinished.difference(timeStarted);
    print(
        'time to first load: ${difference.inMinutes}:${difference.inSeconds}.${difference.inMilliseconds}');
  }

  Future<void> _updateStates() async {
    if (!await _shouldUpdateCache(
        key: _estatesLastUpdatedAtKey, duration: _estateUpdateCacheDuration)) {
      return;
    }

    var qtd;
    final timeStarted = DateTime.now();
    print('>> ESTATES STARTED');
    try {
      final estates = await AppApi.instance.getEstates();

      if (await isFirstRun) {
        await EstateRepository.instance.batchInsert(estates);
      } else {
        // TODO: update estates
      }

      await _setLastUpdatedAt(_estatesLastUpdatedAtKey);
      qtd = estates.length;
    } catch (e) {
      print('Não foi possível atualizar os estados: $e');
    }

    final timeFinished = DateTime.now();
    final difference = timeFinished.difference(timeStarted);
    print(
        '>> ESTATES FINISHED: $qtd in ${difference.inMinutes}:${difference.inSeconds}.${difference.inMilliseconds}');
  }

  Future<void> _updateCities() async {
    if (!await _shouldUpdateCache(
        key: _citiesLastUpdatedAtKey, duration: _citiesUpdateCacheDuration)) {
      return;
    }

    var qtd;
    final timeStarted = DateTime.now();
    print('>> CITIES STARTED');
    try {
      final cities = await AppApi.instance.getCities();

      if (await isFirstRun) {
        await CityRepository.instance.batchInsert(cities);
      } else {
        // TODO: update cities
      }

      await _setLastUpdatedAt(_citiesLastUpdatedAtKey);
      qtd = cities.length;
    } catch (e) {
      print('Não foi possível atualizar as cidades: $e');
    }

    final timeFinished = DateTime.now();
    final difference = timeFinished.difference(timeStarted);
    print(
        '>> CITIES FINISHED: $qtd in ${difference.inMinutes}:${difference.inSeconds}.${difference.inMilliseconds}');
  }

  Future<void> _updateGroups() async {
    if (!await _shouldUpdateCache(
        key: _groupsLastUpdatedAtKey, duration: _groupsUpdateCacheDuration)) {
      return;
    }

    var qtd;
    final timeStarted = DateTime.now();
    print('>> GROUPS STARTED');
    try {
      final groups = await AppApi.instance.getGroups();

      if (await isFirstRun) {
        await GroupRepository.instance.batchInsert(groups);
      } else {
        // TODO: update groups
      }

      await _setLastUpdatedAt(_groupsLastUpdatedAtKey);
      qtd = groups.length;
    } catch (e) {
      print('Não foi possível atualizar os grupos: $e');
    }

    final timeFinished = DateTime.now();
    final difference = timeFinished.difference(timeStarted);
    print(
        '>> GROUPS FINISHED: $qtd in ${difference.inMinutes}:${difference.inSeconds}.${difference.inMilliseconds}');
  }

  Future<void> _updateRegions() async {
    if (!await _shouldUpdateCache(
        key: _regionsLastUpdatedAtKey, duration: _regionsUpdateCacheDuration)) {
      return;
    }

    var qtd;
    final timeStarted = DateTime.now();
    print('>> REGIONS STARTED');
    try {
      final regions = await AppApi.instance.getRegions();

      if (await isFirstRun) {
        await RegionRepository.instance.batchInsert(regions);
      } else {
        // TODO: update regions
      }

      await _setLastUpdatedAt(_regionsLastUpdatedAtKey);
      qtd = regions.length;
    } catch (e) {
      print('Não foi possível atualizar as regiões: $e');
    }

    final timeFinished = DateTime.now();
    final difference = timeFinished.difference(timeStarted);
    print(
        '>> REGIONS FINISHED: $qtd in ${difference.inMinutes}:${difference.inSeconds}.${difference.inMilliseconds}');
  }

  Future<void> _updateCompanyUnits() async {
    if (!await _shouldUpdateCache(
        key: _companyUnitsLastUpdatedAtKey,
        duration: _companyUnitsUpdateCacheDuration)) {
      return;
    }

    var qtd;
    final timeStarted = DateTime.now();
    print('>> COMPANY UNITS STARTED');
    try {
      final companyUnits = await AppApi.instance.getCompanyUnits();

      if (await isFirstRun) {
        await CompanyUnitRepository.instance.batchInsert(companyUnits);
      } else {
        // TODO: update company units
      }

      await _setLastUpdatedAt(_companyUnitsLastUpdatedAtKey);
      qtd = companyUnits.length;
    } catch (e) {
      print('Não foi possível atualizar as unidades: $e');
    }

    final timeFinished = DateTime.now();
    final difference = timeFinished.difference(timeStarted);
    print(
        '>> COMPANY UNITS FINISHED: $qtd in ${difference.inMinutes}:${difference.inSeconds}.${difference.inMilliseconds}');
  }

  Future<void> _updatePriceLists() async {
    if (!await _shouldUpdateCache(
        key: _priceListLastUpdatedAtKey,
        duration: _priceListUpdateCacheDuration)) {
      return;
    }

    var qtd;
    final timeStarted = DateTime.now();
    print('>> PRICE LIST STARTED');
    try {
      final priceLists = await AppApi.instance.getPriceLists();

      if (await isFirstRun) {
        await PriceListRepository.instance.batchInsert(priceLists);
      } else {
        // TODO: update price lists
      }

      await _setLastUpdatedAt(_priceListLastUpdatedAtKey);
      qtd = priceLists.length;
    } catch (e) {
      print('Não foi possível atualizar as tabelas de preço: $e');
    }

    final timeFinished = DateTime.now();
    final difference = timeFinished.difference(timeStarted);
    print(
        '>> PRICE LIST FINISHED: $qtd in ${difference.inMinutes}:${difference.inSeconds}.${difference.inMilliseconds}');
  }

  Future<void> _updatePaymentTerms() async {
    if (!await _shouldUpdateCache(
        key: _paymentTermLastUpdatedAtKey,
        duration: _paymentTermUpdateCacheDuration)) {
      return;
    }

    var qtd;
    final timeStarted = DateTime.now();
    print('>> PAYMENT TERMS STARTED');
    try {
      final paymentTerms = await AppApi.instance.getPaymentTerms();

      if (await isFirstRun) {
        await PaymentTermRepository.instance.batchInsert(paymentTerms);
      } else {
        // TODO: update payment terms
      }

      await _setLastUpdatedAt(_paymentTermLastUpdatedAtKey);
      qtd = paymentTerms.length;
    } catch (e) {
      print('Não foi possível atualizar as tabelas de preço: $e');
    }

    final timeFinished = DateTime.now();
    final difference = timeFinished.difference(timeStarted);
    print(
        '>> PAYMENT TERMS FINISHED: $qtd in ${difference.inMinutes}:${difference.inSeconds}.${difference.inMilliseconds}');
  }

  Future<void> _updateProductFamilies() async {
    if (!await _shouldUpdateCache(
        key: _productFamilyLastUpdatedAtKey,
        duration: _productFamilyUpdateCacheDuration)) {
      return;
    }

    var qtd;
    final timeStarted = DateTime.now();
    print('>> PRODUCT FAMILIES STARTED');
    try {
      final productFamilies = await AppApi.instance.getProductFamilies();

      if (await isFirstRun) {
        await ProductFamilyRepository.instance.batchInsert(productFamilies);
      } else {
        // TODO: update product families
      }

      await _setLastUpdatedAt(_productFamilyLastUpdatedAtKey);
      qtd = productFamilies.length;
    } catch (e) {
      print('Não foi possível atualizar as famílias: $e');
    }

    final timeFinished = DateTime.now();
    final difference = timeFinished.difference(timeStarted);
    print(
        '>> PRODUCT FAMILIES FINISHED: $qtd in ${difference.inMinutes}:${difference.inSeconds}.${difference.inMilliseconds}');
  }

  Future<void> _updateProductBrands() async {
    if (!await _shouldUpdateCache(
        key: _productBrandLastUpdatedAtKey,
        duration: _productBrandUpdateCacheDuration)) {
      return;
    }

    var qtd;
    final timeStarted = DateTime.now();
    print('>> PRODUCT BRANDS STARTED');
    try {
      final productBrands = await AppApi.instance.getProductBrands();

      if (await isFirstRun) {
        await ProductBrandRepository.instance.batchInsert(productBrands);
      } else {
        // TODO: update product brands
      }

      await _setLastUpdatedAt(_productBrandLastUpdatedAtKey);
      qtd = productBrands.length;
    } catch (e) {
      print('Não foi possível atualizar as marcas: $e');
    }

    final timeFinished = DateTime.now();
    final difference = timeFinished.difference(timeStarted);
    print(
        '>> PRODUCT BRANDS FINISHED: $qtd in ${difference.inMinutes}:${difference.inSeconds}.${difference.inMilliseconds}');
  }

  Future<void> _updateProducts() async {
    if (!await _shouldUpdateCache(
        key: _productsLastUpdatedAtKey,
        duration: _productsUpdateCacheDuration)) {
      return;
    }

    var qtd;
    final timeStarted = DateTime.now();
    print('>> PRODUCTS STARTED');
    try {
      final companyUnits = await CompanyUnitRepository.instance.all();

      List<GetProductResponse> products = [];
      for (final unit in companyUnits) {
        products = await AppApi.instance.getProducts(companyUnitId: unit.id);

        print(
            'PRODUCTS TRYING >> ${products.length} for company unit ${unit.id}');
        if (await isFirstRun) {
          await ProductRepository.instance.batchInsert(products);
        } else {
          // TODO: update products
        }
        print(
            'PRODUCTS TRYING DONE >> ${products.length} for company unit ${unit.id}');
      }

      await _setLastUpdatedAt(_productsLastUpdatedAtKey);
      qtd = products.length;
    } catch (e) {
      print('Não foi possível atualizar os produtos: $e');
    }

    final timeFinished = DateTime.now();
    final difference = timeFinished.difference(timeStarted);
    print(
        '>> PRODUCTS FINISHED: $qtd in ${difference.inMinutes}:${difference.inSeconds}.${difference.inMilliseconds}');
  }

  Future<void> _updateCustomers() async {
    if (!await _shouldUpdateCache(
        key: _customersLastUpdatedAtKey,
        duration: _customersUpdateCacheDuration)) {
      return;
    }

    var qtd;
    final timeStarted = DateTime.now();
    print('>> CUSTOMERS STARTED');
    try {
      // final customersToUpdate =
      //     await CustomerRepository.instance.findByNotSynced();
      // for (var c in customersToUpdate) {
      //   // send customers that was not synced yet
      //   final data = _buildCustomerData(c);
      //   final customerId = await AppApi.instance.postCustomer(data);
      //   c = c.copyWith(customerId: customerId, synced: true);
      //   CustomerRepository.instance.update(c);
      // }

      // get customers from api
      final customers = await AppApi.instance.getCustomers();
      await CustomerRepository.instance.batchInsert(customers);

      await _setLastUpdatedAt(_customersLastUpdatedAtKey);
      qtd = customers.length;
    } catch (e) {
      print('Não foi possível atualizar os clientes: $e');
    }

    final timeFinished = DateTime.now();
    final difference = timeFinished.difference(timeStarted);
    print(
        '>> CUSTOMERS FINISHED: $qtd in ${difference.inMinutes}:${difference.inSeconds}.${difference.inMilliseconds}');
  }

  Map<String, dynamic> _buildCustomerData(Customer customer) {
    return {
      'nome': customer.socialName,
      'nome_fantasia': customer.fantasyName,
      'cnpj_cpf': customer.document,
      'cep': customer.zipCode,
      'logradouro': customer.address,
      'numero': customer.addressNumber,
      'complemento': customer.addressComplement,
      'bairro': customer.neighborhood,
      'id_municipio': customer.cityId,
      'id_grupo': customer.groupId,
      'id_regiao': customer.regionId,
      'observacao': customer.note,
      'id_rep': customer.representativeId
    };
  }

  Future<bool> _shouldUpdateCache(
      {required String key, required Duration duration}) async {
    final instance = await SharedPreferences.getInstance();

    if (!instance.containsKey(key)) {
      return true;
    }

    final lastUpdatedAt =
        DateTime.fromMillisecondsSinceEpoch(instance.getInt(key)!);
    return lastUpdatedAt.add(duration).isBefore(DateTime.now());
  }

  Future<void> _setLastUpdatedAt(String key) async {
    final instance = await SharedPreferences.getInstance();
    await instance.setInt(key, DateTime.now().millisecondsSinceEpoch);
  }

  Future<bool> shouldUpdateCache() async {
    return await _shouldUpdateCache(
            key: _estatesLastUpdatedAtKey,
            duration: _estateUpdateCacheDuration) ||
        await _shouldUpdateCache(
            key: _citiesLastUpdatedAtKey,
            duration: _citiesUpdateCacheDuration) ||
        await _shouldUpdateCache(
            key: _groupsLastUpdatedAtKey,
            duration: _groupsUpdateCacheDuration) ||
        await _shouldUpdateCache(
            key: _regionsLastUpdatedAtKey,
            duration: _regionsUpdateCacheDuration) ||
        await _shouldUpdateCache(
            key: _customersLastUpdatedAtKey,
            duration: _customersUpdateCacheDuration);
  }

  Future<bool> get isFirstRun async {
    if (_isFirstRun != null) {
      return _isFirstRun!;
    }

    final instance = await SharedPreferences.getInstance();
    if (instance.containsKey('data_cached')) {
      _isFirstRun = false;
    } else {
      await instance.setBool('data_cached', true);
      _isFirstRun = true;
    }

    return _isFirstRun!;
  }
}
