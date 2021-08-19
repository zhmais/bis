import 'package:bis/database/repositories/customer_repository.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:flutter/material.dart';
import 'package:bis/extensions/string_extensions.dart';

class CustomersController {
  final searchController = TextEditingController();

  List<Customer> _customers = [];
  List<Customer> get customers => _customers;

  List<Customer> _filteredCustomers = [];
  List<Customer> get filteredCustomers => _filteredCustomers;

  Future<bool> build() async {
    if (_customers.isEmpty) {
      await loadCustomers();
      _filteredCustomers = _customers;
    }
    return true;
  }

  void clearSearch() {
    searchController.text = '';
    _filteredCustomers = _customers;
  }

  Future<void> loadCustomers() async {
    _customers = await CustomerRepository.instance.all();
  }

  void filterCustomers(String query) {
    _filteredCustomers = _customers
        .where((element) => element.fantasyName.containsIgnoreCase(query))
        .toList();
  }

  Future<void> openNewCustomerRegister(BuildContext context) async {
    await Navigator.pushNamed(context, '/customer_register');
    await loadCustomers();
  }

  Future<void> openEditCustomerRegister(
      BuildContext context, Customer customer) async {
    await Navigator.pushNamed(context, '/customer_register',
        arguments: customer);
    await loadCustomers();
  }
}
