import 'package:bis/database/repositories/city_repository.dart';
import 'package:bis/database/repositories/customer_repository.dart';
import 'package:bis/database/repositories/estate_repository.dart';
import 'package:bis/shared/models/city.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/models/estate.dart';
import 'package:flutter/material.dart';

class CustomersController {
  final queryController = TextEditingController();

  List<Customer> _customers = [];
  List<Customer> get customers => _customers;

  List<Estate> estates = [];
  Estate? estate;

  List<City> cities = [];
  City? city;

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    estates = await EstateRepository.instance.all();
    estates.insert(0, estateAll);
    estate = estates.first;

    cities.insert(0, cityAll);
    city = cities.first;

    await query();
    _initialized = true;
  }

  Future<void> query() async {
    final query = queryController.text;
    _customers = await CustomerRepository.instance.query(
      customerId: int.tryParse(query),
      socialName: query,
      fantasyName: query,
      uf: estate?.uf == 'TD' ? '' : estate?.uf,
      cityName: city?.uf == 'TD' ? '' : city?.name,
    );
  }

  Future<void> clearSearch() async {
    queryController.text = '';
    await query();
  }

  Future<void> openNewCustomerRegister(BuildContext context) async {
    await Navigator.pushNamed(context, '/customer_register');
    await query();
  }

  Future<void> openEditCustomerRegister(
      BuildContext context, Customer customer) async {
    await Navigator.pushNamed(context, '/customer_register',
        arguments: customer);
    await query();
  }

  Future<void> estateSelected(Estate estate) async {
    this.estate = estate;
    cities = await CityRepository.instance.findByUf(estate.uf);
    cities.insert(0, cityAll);
    city = cities.first;
    await query();
  }

  Future<void> citySelected(City city) async {
    this.city = city;
    await query();
  }

  Future<String> getCity(int cityId) async {
    final city = await CityRepository.instance.findById(cityId);
    return '${city!.name} / ${city.uf}';
  }

  Estate get estateAll => Estate(uf: 'TD', name: 'Todos');
  City get cityAll => City(id: 0, name: 'Todos', uf: 'TD');
}
