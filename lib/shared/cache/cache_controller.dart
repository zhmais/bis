import 'package:bis/apis/app/app_api.dart';
import 'package:bis/database/repositories/city_repository.dart';
import 'package:bis/database/repositories/customer_repository.dart';
import 'package:bis/database/repositories/group_repository.dart';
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

  final String _customersLastUpdatedAtKey = 'customers_last_updated_at';
  final Duration _customersUpdateCacheDuration =
      Duration(hours: 12); // twice a day

  Future<void> updateCache({
    bool estates = true,
    bool cities = true,
    bool groups = true,
    bool regions = true,
    bool customers = true,
  }) async {
    final instance = await SharedPreferences.getInstance();
    if (!instance.containsKey('user')) {
      return;
    }

    final timeStarted = DateTime.now();

    if (estates) await _updateStates();
    if (cities) await _updateCities();
    if (regions) await _updateGroups();
    if (customers) await _updateRegions();
    if (customers) await _updateCustomers();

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

    try {
      final estates = await AppApi.instance.getEstates();
      await EstateRepository.instance.batchInsertOrUpdate(estates);

      await _setLastUpdatedAt(_estatesLastUpdatedAtKey);
    } catch (e) {
      print('Não foi possível atualizar os estados: $e');
    }
  }

  Future<void> _updateCities() async {
    if (!await _shouldUpdateCache(
        key: _citiesLastUpdatedAtKey, duration: _citiesUpdateCacheDuration)) {
      return;
    }

    try {
      final estates = await AppApi.instance.getEstates();
      for (var e in estates) {
        final cities = await AppApi.instance.getCities(e.uf);
        await CityRepository.instance.batchInsertOrUpdate(cities);
      }

      await _setLastUpdatedAt(_citiesLastUpdatedAtKey);
    } catch (e) {
      print('Não foi possível atualizar as cidades: $e');
    }
  }

  Future<void> _updateGroups() async {
    if (!await _shouldUpdateCache(
        key: _groupsLastUpdatedAtKey, duration: _groupsUpdateCacheDuration)) {
      return;
    }

    try {
      final groups = await AppApi.instance.getGroups();
      await GroupRepository.instance.batchInsertOrUpdate(groups);

      await _setLastUpdatedAt(_groupsLastUpdatedAtKey);
    } catch (e) {
      print('Não foi possível atualizar os grupos: $e');
    }
  }

  Future<void> _updateRegions() async {
    if (!await _shouldUpdateCache(
        key: _regionsLastUpdatedAtKey, duration: _regionsUpdateCacheDuration)) {
      return;
    }

    try {
      final regions = await AppApi.instance.getRegions();
      await RegionRepository.instance.batchInsertOrUpdate(regions);

      await _setLastUpdatedAt(_regionsLastUpdatedAtKey);
    } catch (e) {
      print('Não foi possível atualizar as regiões: $e');
    }
  }

  // twice a day
  Future<void> _updateCustomers() async {
    if (!await _shouldUpdateCache(
        key: _customersLastUpdatedAtKey,
        duration: _customersUpdateCacheDuration)) {
      return;
    }

    try {
      final customersToUpdate =
          await CustomerRepository.instance.findByNotSynced();
      for (var c in customersToUpdate) {
        // send customers that was not synced yet
        final data = _buildCustomerData(c);
        final customerId = await AppApi.instance.postCustomer(data);
        c = c.copyWith(customerId: customerId, synced: true);
        CustomerRepository.instance.update(c);
      }

      // get customers from api
      final customers = await AppApi.instance.getCustomers();
      await CustomerRepository.instance.batchInsertOrUpdate(customers);

      await _setLastUpdatedAt(_customersLastUpdatedAtKey);
    } catch (e) {
      print('Não foi possível atualizar os clientes: $e');
    }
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
}
