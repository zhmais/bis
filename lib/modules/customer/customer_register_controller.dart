import 'package:bis/apis/app/app_api.dart';
import 'package:bis/database/repositories/city_repository.dart';
import 'package:bis/database/repositories/customer_repository.dart';
import 'package:bis/database/repositories/estate_repository.dart';
import 'package:bis/database/repositories/group_repository.dart';
import 'package:bis/database/repositories/region_repository.dart';
import 'package:bis/shared/models/city.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/models/estate.dart';
import 'package:bis/shared/models/group.dart';
import 'package:bis/shared/models/region.dart';
import 'package:bis/shared/widgets/alert_dialog/alert_dialog_widget.dart';
import 'package:flutter/material.dart';

class CustomerRegisterController {
  final formKey = GlobalKey<FormState>();
  final socialNameController = TextEditingController();
  final fantasyNameController = TextEditingController();
  final documentController = TextEditingController();
  final zipCodeController = TextEditingController();
  final addressController = TextEditingController();
  final addressNumberController = TextEditingController();
  final complementController = TextEditingController();
  final neighbornhoodController = TextEditingController();
  final noteController = TextEditingController();

  List<Estate> estates = [];
  Estate? estate;

  List<City> cities = [];
  City? city;

  List<Group> groups = [];
  Group? group;

  List<Region> regions = [];
  Region? region;

  Customer? _customer;
  Customer get customer => _customer!;

  bool addressNoNumber = false;
  bool canEdit = true;

  Future<bool> init(Customer? customer) async {
    estates = await EstateRepository.instance.all();
    groups = await GroupRepository.instance.all();
    regions = await RegionRepository.instance.all();

    if (customer != null) {
      _customer = customer;
      await loadCustomer();
    }

    canEdit = customer == null;
    return true;
  }

  String? socialNameValidator(String? value) =>
      value?.isEmpty ?? true ? 'Este campo é obrigatório' : null;

  String? fantasyNameValidator(String? value) =>
      value?.isEmpty ?? true ? 'Este campo é obrigatório' : null;

  String? documentValidator(String? value) =>
      value?.isEmpty ?? true ? 'Este campo é obrigatório' : null;

  String? zipCodeValidator(String? value) =>
      value?.isEmpty ?? true ? 'Este campo é obrigatório' : null;

  String? addressValidator(String? value) =>
      value?.isEmpty ?? true ? 'Este campo é obrigatório' : null;

  String? addressNumberValidator(String? value) =>
      value?.isEmpty ?? true ? 'Este campo é obrigatório' : null;

  String? complementValidator(String? value) =>
      value?.isEmpty ?? true ? 'Este campo é obrigatório' : null;

  String? neighborhoodValidator(String? value) =>
      value?.isEmpty ?? true ? 'Este campo é obrigatório' : null;

  String? estateValidator(Estate? value) =>
      value == null ? 'Este campo é obrigatório' : null;

  String? cityValidator(City? value) =>
      value == null ? 'Este campo é obrigatório' : null;

  String? groupValidator(Group? value) =>
      value == null ? 'Este campo é obrigatório' : null;

  String? regionValidator(Region? value) =>
      value == null ? 'Este campo é obrigatório' : null;

  Future<void> loadCustomer() async {
    socialNameController.text = customer.socialName;
    fantasyNameController.text = customer.fantasyName;
    documentController.text = customer.document;
    zipCodeController.text = customer.zipCode;
    addressController.text = customer.address;
    addressNumberController.text = customer.addressNumber;
    complementController.text = customer.addressComplement;
    neighbornhoodController.text = customer.neighborhood;
    noteController.text = customer.note;

    city = await CityRepository.instance.findById(customer.cityId);
    estate = estates.singleWhere((element) => element.uf == city!.uf);
    cities = await CityRepository.instance.findByUf(estate!.uf);

    try {
      group = groups.singleWhere((element) => element.id == customer.groupId);
    } catch (e) {
      group = null;
    }

    try {
      region =
          regions.singleWhere((element) => element.id == customer.regionId);
    } catch (e) {
      region = null;
    }

    if (customer.addressNumber == 'SN') {
      addressNoNumber = true;
    }
  }

  void toggleAddressNoNumber(bool noNumber) {
    addressNoNumber = noNumber;
    if (noNumber) {
      addressNumberController.text = 'SN';
    } else {
      if (addressNumberController.text == 'SN') {
        addressNumberController.text = '';
      }
    }
  }

  Future<void> estateSelected(Estate estate) async {
    this.estate = estate;
    cities = await CityRepository.instance.findByUf(estate.uf);
    city = cities.first;
  }

  Future<void> save(BuildContext context) async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    var customer = Customer(
        id: this.customer.id ?? null,
        representativeId: 825,
        cityId: city!.id,
        groupId: group!.id,
        regionId: region?.id,
        socialName: socialNameController.text,
        fantasyName: fantasyNameController.text,
        document: documentController.text,
        zipCode: zipCodeController.text,
        address: addressController.text,
        addressNumber: addressNumberController.text,
        addressComplement: complementController.text,
        neighborhood: neighbornhoodController.text,
        note: noteController.text,
        synced: false);

    try {
      if (customer.id == null) {
        createCustomer(customer);
      } else {
        updateCustomer(customer);
      }

      await AlertDialogWidget.show(
          context: context,
          title: 'Cadastro de cliente',
          message: 'Cliente salvo com sucesso',
          positiveActionLabel: 'Ok',
          positiveAction: () => Navigator.pop(context));
      Navigator.pop(context);
    } catch (e) {
      await AlertDialogWidget.show(
          context: context,
          title: 'Oops',
          message:
              'Não conseguimos salvar o cliente, por favor, tente novamente.',
          positiveActionLabel: 'Ok',
          positiveAction: () => Navigator.pop(context));
      print('Não foi possível salvar o cliente: $e');
    }
  }

  Future<void> createCustomer(Customer customer) async {
    final id = await CustomerRepository.instance.create(customer);
    final customerId = await createCustomerOnApi(customer);
    customer = customer.copyWith(
      id: id,
      customerId: customerId,
      synced: true,
    );
    CustomerRepository.instance.update(customer);
  }

  Future<void> updateCustomer(Customer customer) async {
    await CustomerRepository.instance.update(customer);
    // TODO: chamada na api para atualizar cadastro do cliente
  }

  Future<int> createCustomerOnApi(Customer customer) async {
    final data = {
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
    return await AppApi.instance.postCustomer(data);
  }
}
