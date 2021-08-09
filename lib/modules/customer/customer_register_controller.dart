import 'package:bis/database/repositories/customer_repository.dart';
import 'package:bis/shared/models/customer_model.dart';
import 'package:flutter/material.dart';

class CustomerRegisterController {
  final formKey = GlobalKey<FormState>();
  final socialNameController = TextEditingController();
  final fantasyNameController = TextEditingController();
  final documentController = TextEditingController();

  CustomerModel? _customer;

  CustomerModel? get customer => _customer;

  String? socialNameValidator(String? value) =>
      value?.isEmpty ?? true ? 'Este campo é obrigatório' : null;

  String? fantasyNameValidator(String? value) =>
      value?.isEmpty ?? true ? 'Este campo é obrigatório' : null;

  String? documentValidator(String? value) =>
      value?.isEmpty ?? true ? 'Este campo é obrigatório' : null;

  Future<void> save() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    var customer = CustomerModel(
        socialName: socialNameController.text,
        fantasyName: fantasyNameController.text,
        document: documentController.text);

    final repo = CustomerRepository();
    int id = await repo.create(customer);
    // customer.copyWith(id: id);
    print('customerId: $id');
  }
}
