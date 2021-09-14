import 'package:bis/database/repositories/customer_repository.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:flutter/material.dart';

class CustomerSearchController {
  final queryController = TextEditingController();
  final Map<String, dynamic> arguments;

  CustomerSearchController(this.arguments);

  List<Customer> _customers = [];
  List<Customer> get customers => _customers;

  Future<void> search() async {
    final query = queryController.text;
    _customers = await CustomerRepository.instance
        .query(socialName: query, fantasyName: query, document: query);
  }

  void select(BuildContext context, Customer select) {
    arguments['customerId'] = select.customerId;
    Navigator.pushNamed(context, '/price_list_search', arguments: arguments);
  }
}
