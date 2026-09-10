import 'package:bis/apis/app/app_api.dart';
import 'package:bis/apis/app/methods/get_products.dart';
import 'package:bis/database/db_provider.dart';
import 'package:bis/database/repositories/app_settings_repository.dart';
import 'package:bis/database/repositories/city_repository.dart';
import 'package:bis/database/repositories/company_unit_repository.dart';
import 'package:bis/database/repositories/customer_payment_term_repository.dart';
import 'package:bis/database/repositories/customer_price_list_repository.dart';
import 'package:bis/database/repositories/customer_repository.dart';
import 'package:bis/database/repositories/group_repository.dart';
import 'package:bis/database/repositories/payment_term_repository.dart';
import 'package:bis/database/repositories/price_list_repository.dart';
import 'package:bis/database/repositories/product_brand_repository.dart';
import 'package:bis/database/repositories/product_family_repository.dart';
import 'package:bis/database/repositories/product_repository.dart';
import 'package:bis/database/repositories/product_stock_repository.dart';
import 'package:bis/database/repositories/region_repository.dart';
import 'package:bis/database/repositories/estate_repository.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/widgets/future_progress_dialog/future_progress_dialog_widget.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class CacheController {
  final String _estatesLastUpdatedAtKey = 'states_last_updated_at';
  final Duration _estateUpdateCacheDuration = Duration(days: 365); // ~ one year

  final String _citiesLastUpdatedAtKey = 'cities_last_updated_at';
  final Duration _citiesUpdateCacheDuration = Duration(days: 90); // ~ three months

  final String _groupsLastUpdatedAtKey = 'groups_last_updated_at';
  final Duration _groupsUpdateCacheDuration = Duration(days: 7); // once a week

  final String _regionsLastUpdatedAtKey = 'regions_last_updated_at';
  final Duration _regionsUpdateCacheDuration = Duration(days: 7); // once a week

  final String _companyUnitsLastUpdatedAtKey = 'company_units_last_updated_at';
  final Duration _companyUnitsUpdateCacheDuration = Duration(days: 7); // once a week

  final String _priceListLastUpdatedAtKey = 'price_list_last_updated_at';
  final Duration _priceListUpdateCacheDuration = Duration(hours: 24); // daily

  final String _customerPriceListLastUpdatedAtKey = 'customer_price_list_last_updated_at';
  final Duration _customerPriceListUpdateCacheDuration = Duration(hours: 24); // daily

  final String _paymentTermLastUpdatedAtKey = 'payment_term_last_updated_at';
  final Duration _paymentTermUpdateCacheDuration = Duration(hours: 24); // daily

  final String _customerPaymentTermLastUpdatedAtKey = 'customer_payment_term_last_updated_at';
  final Duration _customerPaymentTermUpdateCacheDuration = Duration(hours: 24); // daily

  final String _productFamilyLastUpdatedAtKey = 'product_family_last_updated_at';
  final Duration _productFamilyUpdateCacheDuration = Duration(hours: 24); // daily

  final String _productBrandLastUpdatedAtKey = 'product_brand_last_updated_at';
  final Duration _productBrandUpdateCacheDuration = Duration(hours: 24); // daily

  final String _productsLastUpdatedAtKey = 'products_last_updated_at';
  final Duration _productsUpdateCacheDuration = Duration(hours: 1); // daily

  final String _productStockLastUpdatedAtKey = 'products_stock_last_updated_at';
  final Duration _productStockUpdateCacheDuration = Duration(hours: 1); // daily

  final String _customersLastUpdatedAtKey = 'customers_last_updated_at';
  final Duration _customersUpdateCacheDuration = Duration(hours: 12); // twice a day

  Future<void> updateCache(BuildContext context) async {
    if (!Settings.instance.loggedIn) return;

    final timeStarted = DateTime.now();

    await WakelockPlus.enable();

    await FutureProgressDialogWidget.show(context, _updateStates(), message: 'Etapa: 1/14\nAtualizado estados...');
    await FutureProgressDialogWidget.show(context, _updateCities(), message: 'Etapa: 2/14\nAtualizado cidades...');
    await FutureProgressDialogWidget.show(context, _updateGroups(), message: 'Etapa: 3/14\nAtualizado grupos...');
    await FutureProgressDialogWidget.show(context, _updateRegions(), message: 'Etapa: 4/14\nAtualizado regiões...');
    await FutureProgressDialogWidget.show(context, _updateCustomers(), message: 'Etapa: 5/14\nAtualizado clientes...');
    await FutureProgressDialogWidget.show(context, _updateCompanyUnits(), message: 'Etapa: 6/14\nAtualizado empresas...');
    await FutureProgressDialogWidget.show(context, _updatePriceLists(), message: 'Etapa: 7/14\nAtualizado tabelas de preços...');
    await FutureProgressDialogWidget.show(context, _updateCustomerPriceLists(), message: 'Etapa: 8/14\nAtualizado tabelas de preços clientes...');
    await FutureProgressDialogWidget.show(context, _updatePaymentTerms(), message: 'Etapa: 9/14\nAtualizado condições de pagamento...');
    await FutureProgressDialogWidget.show(context, _updateCustomerPaymentTerm(), message: 'Etapa: 10/14\nAtualizado condições de pagamento clientes...');
    await FutureProgressDialogWidget.show(context, _updateProductFamilies(), message: 'Etapa: 11/14\nAtualizado familias de produto...');
    await FutureProgressDialogWidget.show(context, _updateProductBrands(), message: 'Etapa: 12/14\nAtualizado marcas de produto...');
    await FutureProgressDialogWidget.show(context, _updateProducts(), message: 'Etapa: 13/14\nAtualizado produtos...');
    await FutureProgressDialogWidget.show(context, _updateProductStock(), message: 'Etapa: 14/14\nAtualizado estoque...');
    await WakelockPlus.disable();

    final timeFinished = DateTime.now();
    final difference = timeFinished.difference(timeStarted);
    print('time to first load: ${difference.inMinutes}:${difference.inSeconds}.${difference.inMilliseconds}');
  }

  Future<void> clearData() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.clear();
    await AppSettingsRepository.instance.clear();
    await DBProvider.instance.clearData();
  }

  Future<void> _updateStates() async {
    if (!await _shouldUpdateCache(key: _estatesLastUpdatedAtKey, duration: _estateUpdateCacheDuration)) {
      return;
    }

    try {
      final estates = await AppApi.instance.getEstates();
      await EstateRepository.instance.batchUpdateData(estates);
      await _setLastUpdatedAt(_estatesLastUpdatedAtKey);
    } catch (e) {
      print('Não foi possível atualizar os estados: $e');
    }
  }

  Future<void> _updateCities() async {
    if (!await _shouldUpdateCache(key: _citiesLastUpdatedAtKey, duration: _citiesUpdateCacheDuration)) {
      return;
    }

    try {
      final cities = await AppApi.instance.getCities();
      await CityRepository.instance.batchUpdateData(cities);
      await _setLastUpdatedAt(_citiesLastUpdatedAtKey);
    } catch (e) {
      print('Não foi possível atualizar as cidades: $e');
    }
  }

  Future<void> _updateGroups() async {
    if (!await _shouldUpdateCache(key: _groupsLastUpdatedAtKey, duration: _groupsUpdateCacheDuration)) {
      return;
    }

    try {
      final groups = await AppApi.instance.getGroups();
      await GroupRepository.instance.batchUpdateData(groups);
      await _setLastUpdatedAt(_groupsLastUpdatedAtKey);
    } catch (e) {
      print('Não foi possível atualizar os grupos: $e');
    }
  }

  Future<void> _updateRegions() async {
    if (!await _shouldUpdateCache(key: _regionsLastUpdatedAtKey, duration: _regionsUpdateCacheDuration)) {
      return;
    }

    try {
      final regions = await AppApi.instance.getRegions();
      await RegionRepository.instance.batchUpdateData(regions);
      await _setLastUpdatedAt(_regionsLastUpdatedAtKey);
    } catch (e) {
      print('Não foi possível atualizar as regiões: $e');
    }
  }

  Future<void> _updateCustomers() async {
    if (!await _shouldUpdateCache(key: _customersLastUpdatedAtKey, duration: _customersUpdateCacheDuration)) {
      return;
    }

    try {
      final customersToUpdate = await CustomerRepository.instance.findByNotSynced();
      for (var customer in customersToUpdate) {
        final data = _buildCustomerData(customer);
        final response = await AppApi.instance.postCustomer(data);
        customer = customer.copyWith(customerId: response.id, synced: true);
        CustomerRepository.instance.update(customer);
      }

      // get customers from api
      final customers = await AppApi.instance.getCustomers();
      await CustomerRepository.instance.batchUpdateData(customers);
      await _setLastUpdatedAt(_customersLastUpdatedAtKey);
    } catch (e) {
      print('Não foi possível atualizar os clientes: $e');
    }
  }

  Future<void> _updateCompanyUnits() async {
    if (!await _shouldUpdateCache(key: _companyUnitsLastUpdatedAtKey, duration: _companyUnitsUpdateCacheDuration)) {
      return;
    }

    try {
      final companyUnits = await AppApi.instance.getCompanyUnits();
      await CompanyUnitRepository.instance.batchUpdateData(companyUnits);
      await _setLastUpdatedAt(_companyUnitsLastUpdatedAtKey);

      var settings = await AppSettingsRepository.instance.get();
      settings = settings!.copyWith(isSingleCompany: companyUnits.length == 1);
      await AppSettingsRepository.instance.update(settings);
      Settings.instance.replaceWithAppSettings(settings);
    } catch (e) {
      print('Não foi possível atualizar as unidades: $e');
    }
  }

  Future<void> _updatePriceLists() async {
    if (!await _shouldUpdateCache(key: _priceListLastUpdatedAtKey, duration: _priceListUpdateCacheDuration)) {
      return;
    }

    try {
      final priceLists = await AppApi.instance.getPriceLists();
      await PriceListRepository.instance.batchUpdateData(priceLists);
      await _setLastUpdatedAt(_priceListLastUpdatedAtKey);
    } catch (e) {
      print('Não foi possível atualizar as tabelas de preços: $e');
    }
  }

  Future<void> _updateCustomerPriceLists() async {
    if (!await _shouldUpdateCache(key: _customerPriceListLastUpdatedAtKey, duration: _customerPriceListUpdateCacheDuration)) {
      return;
    }

    try {
      final customerPriceList = await AppApi.instance.getCustomerPriceList();
      await CustomerPriceListRepository.instance.batchUpdateData(customerPriceList.items);
      await _setLastUpdatedAt(_customerPriceListLastUpdatedAtKey);
    } catch (e) {
      print('Não foi possível atualizar as tabelas de preços dos clientes: $e');
    }
  }

  Future<void> _updatePaymentTerms() async {
    if (!await _shouldUpdateCache(key: _paymentTermLastUpdatedAtKey, duration: _paymentTermUpdateCacheDuration)) {
      return;
    }

    try {
      final paymentTerms = await AppApi.instance.getPaymentTerms();
      await PaymentTermRepository.instance.batchUpdateData(paymentTerms);
      await _setLastUpdatedAt(_paymentTermLastUpdatedAtKey);
    } catch (e) {
      print('Não foi possível atualizar as condições de pagamento: $e');
    }
  }

  Future<void> _updateCustomerPaymentTerm() async {
    if (!await _shouldUpdateCache(key: _customerPaymentTermLastUpdatedAtKey, duration: _customerPaymentTermUpdateCacheDuration)) {
      return;
    }

    try {
      final customerPaymentTerms = await AppApi.instance.getCustomerPaymentTerms();
      await CustomerPaymentTermRepository.instance.batchUpdateData(customerPaymentTerms.items);
      await _setLastUpdatedAt(_customerPaymentTermLastUpdatedAtKey);
    } catch (e) {
      print('Não foi possível atualizar as condições de pagamento dos clientes: $e');
    }
  }

  Future<void> _updateProductFamilies() async {
    if (!await _shouldUpdateCache(key: _productFamilyLastUpdatedAtKey, duration: _productFamilyUpdateCacheDuration)) {
      return;
    }

    try {
      final productFamilies = await AppApi.instance.getProductFamilies();
      await ProductFamilyRepository.instance.batchUpdateData(productFamilies);
      await _setLastUpdatedAt(_productFamilyLastUpdatedAtKey);
    } catch (e) {
      print('Não foi possível atualizar as famílias: $e');
    }
  }

  Future<void> _updateProductBrands() async {
    if (!await _shouldUpdateCache(key: _productBrandLastUpdatedAtKey, duration: _productBrandUpdateCacheDuration)) {
      return;
    }

    try {
      final productBrands = await AppApi.instance.getProductBrands();
      await ProductBrandRepository.instance.batchUpdateData(productBrands);
      await _setLastUpdatedAt(_productBrandLastUpdatedAtKey);
    } catch (e) {
      print('Não foi possível atualizar as marcas: $e');
    }
  }

  Future<void> _updateProducts() async {
    if (!await _shouldUpdateCache(key: _productsLastUpdatedAtKey, duration: _productsUpdateCacheDuration)) {
      return;
    }

    try {
      final companyUnits = await CompanyUnitRepository.instance.all();

      await ProductRepository.instance.deleteAll();

      List<GetProductResponse> products = [];
      for (final unit in companyUnits) {
        products = await AppApi.instance.getProducts();
        print('PRODUCTS TRYING >> ${products.length} for company unit ${unit.id}');
        await ProductRepository.instance.batchInsertNewData(products);
        print('PRODUCTS TRYING DONE >> ${products.length} for company unit ${unit.id}');
      }

      await _setLastUpdatedAt(_productsLastUpdatedAtKey);
    } catch (e) {
      print('Não foi possível atualizar os produtos: $e');
    }
  }

  Map<String, dynamic> _buildCustomerData(Customer customer) {
    return {'nome': customer.socialName, 'nome_fantasia': customer.fantasyName, 'cnpj_cpf': customer.document, 'insc_estadual': customer.estateRegistration, 'fone': customer.phone, 'email': customer.email, 'cep': customer.zipCode, 'logradouro': customer.address, 'numero': customer.addressNumber, 'complemento': customer.addressComplement, 'bairro': customer.neighborhood, 'id_municipio': customer.cityId, 'id_grupo': customer.groupId, 'id_regiao': customer.regionId, 'observacao': customer.note, 'id_rep': customer.representativeId};
  }

  Future<void> _updateProductStock() async {
    if (!await _shouldUpdateCache(key: _productStockLastUpdatedAtKey, duration: _productStockUpdateCacheDuration)) {
      return;
    }

    try {
      final productStock = await AppApi.instance.getProductsStock();

      await ProductStockRepository.instance.batchUpdateData(productStock);
      await _setLastUpdatedAt(_productBrandLastUpdatedAtKey);
    } catch (e) {
      print('Não foi possível atualizar o estoque: $e');
    }
  }

  Future<bool> _shouldUpdateCache({required String key, required Duration duration}) async {
    final instance = await SharedPreferences.getInstance();

    if (!instance.containsKey(key)) {
      return true;
    }

    final lastUpdatedAt = DateTime.fromMillisecondsSinceEpoch(instance.getInt(key)!);
    return lastUpdatedAt.add(duration).isBefore(DateTime.now());
  }

  Future<void> _setLastUpdatedAt(String key) async {
    final instance = await SharedPreferences.getInstance();
    await instance.setInt(key, DateTime.now().millisecondsSinceEpoch);
  }

  Future<bool> shouldUpdateCache() async {
    return await _shouldUpdateCache(key: _estatesLastUpdatedAtKey, duration: _estateUpdateCacheDuration) || await _shouldUpdateCache(key: _citiesLastUpdatedAtKey, duration: _citiesUpdateCacheDuration) || await _shouldUpdateCache(key: _groupsLastUpdatedAtKey, duration: _groupsUpdateCacheDuration) || await _shouldUpdateCache(key: _regionsLastUpdatedAtKey, duration: _regionsUpdateCacheDuration) || await _shouldUpdateCache(key: _customersLastUpdatedAtKey, duration: _customersUpdateCacheDuration);
  }
}
