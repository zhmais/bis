import 'package:bis/shared/bloc/customers_bloc.dart';
import 'package:bis/shared/models/city.dart';
import 'package:bis/shared/models/estate.dart';
import 'package:flutter/material.dart';

class CustomerSearch2Controller {
  final customersBloc = CustomersBloc();
  final queryController = TextEditingController();
  final estateController = TextEditingController();
  final cityController = TextEditingController();

  Estate? estate;
  City? city;

  void query() {
    final query = queryController.text;
    customersBloc.query(
      customerId: int.tryParse(query),
      query: query,
      uf: estate?.uf,
      city: city?.name,
    );
  }

  void clearSearch() {
    queryController.text = '';
    query();
  }

  Future<void> searchEstate(BuildContext context) async {
    final result =
        await Navigator.pushNamed(context, '/search_estate') as Estate?;
    if (result == null) return;

    estate = result;
    estateController.text = estate!.name;
    query();
  }

  void clearEstate() {
    estate = null;
    estateController.text = '';
    query();
  }

  Future<void> searchCity(BuildContext context) async {
    final result = await Navigator.pushNamed(context, '/search_city',
        arguments: estate?.uf) as City?;
    if (result == null) return;

    city = result;
    cityController.text = city!.name;
    query();
  }

  Future<void> clearCity() async {
    city = null;
    cityController.text = '';
    query();
  }
}
