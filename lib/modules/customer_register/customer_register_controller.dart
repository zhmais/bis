import 'package:bis/apis/app/app_api.dart';
import 'package:bis/apis/app/methods/post_customer.dart';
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
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/widgets/alert_dialog/alert_dialog_widget.dart';
import 'package:bis/shared/widgets/future_progress_dialog/future_progress_dialog_widget.dart';
import 'package:cpf_cnpj_validator/cnpj_validator.dart';
import 'package:cpf_cnpj_validator/cpf_validator.dart';
import 'package:flutter/material.dart';

class CustomerRegisterController {
  final formKey = GlobalKey<FormState>();
  final socialNameController = TextEditingController();
  final fantasyNameController = TextEditingController();
  final documentController = TextEditingController();
  final estateRegistrationController = TextEditingController();
  final phoneNumberController = TextEditingController();
  final emailAddressController = TextEditingController();
  final zipCodeController = TextEditingController();
  final addressController = TextEditingController();
  final addressNumberController = TextEditingController();
  final complementController = TextEditingController();
  final neighbornhoodController = TextEditingController();
  final estateController = TextEditingController();
  final cityController = TextEditingController();
  final groupController = TextEditingController();
  final regionController = TextEditingController();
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

  String? documentValidator(String? value) => value?.isEmpty ?? true
      ? 'Este campo é obrigatório'
      : !(CPFValidator.isValid(value) || CNPJValidator.isValid(value))
          ? 'Valor inválido'
          : null;

  String? phoneNumberValidator(String? value) => value?.isEmpty ?? true
      ? null
      : validatePhoneNumber(value!)
          ? null
          : 'Número inválido';

  String? zipCodeValidator(String? value) => value?.isEmpty ?? true
      ? 'Este campo é obrigatório'
      : validateZipCode(value!)
          ? null
          : 'CEP inválido';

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

  Future<void> loadCustomer() async {
    socialNameController.text = customer.socialName;
    fantasyNameController.text = customer.fantasyName;
    documentController.text = customer.document ?? '';
    estateRegistrationController.text = customer.estateRegistration ?? '';
    phoneNumberController.text = customer.phone ?? '';
    emailAddressController.text = customer.email ?? '';
    zipCodeController.text = customer.zipCode ?? '';
    addressController.text = customer.address;
    addressNumberController.text = customer.addressNumber ?? '';
    complementController.text = customer.addressComplement ?? '';
    neighbornhoodController.text = customer.neighborhood;
    noteController.text = customer.note ?? '';

    city = await CityRepository.instance.findById(customer.cityId);
    cityController.text = city?.name ?? '';

    estate = estates.singleWhere((element) => element.uf == city!.uf);
    estateController.text = estate?.name ?? '';

    cities = await CityRepository.instance.findByUf(estate!.uf);

    try {
      group = groups.singleWhere((element) => element.id == customer.groupId);
      groupController.text = group?.name ?? '';
    } catch (e) {
      group = null;
    }

    try {
      region =
          regions.singleWhere((element) => element.id == customer.regionId);
      regionController.text = region?.name ?? '';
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

  Future<void> searchEstate(BuildContext context) async {
    final result =
        await Navigator.pushNamed(context, '/search_estate') as Estate?;
    if (result == null) return;

    if (estate != result) {
      city = null;
      cityController.text = '';
    }

    estate = result;
    estateController.text = estate!.name;
  }

  Future<void> searchCity(BuildContext context) async {
    final result = await Navigator.pushNamed(context, '/search_city',
        arguments: estate?.uf) as City?;
    if (result == null) return;

    city = result;
    cityController.text = city!.name;
  }

  Future<void> searchGroup(BuildContext context) async {
    final result =
        await Navigator.pushNamed(context, '/search_group') as Group?;
    if (result == null) return;

    group = result;
    groupController.text = group!.name;
  }

  Future<void> searchRegion(BuildContext context) async {
    final result =
        await Navigator.pushNamed(context, '/search_region') as Region?;
    if (result == null) return;

    region = result;
    regionController.text = region!.name;
  }

  bool validatePhoneNumber(String phoneNumber) {
    RegExp regex = RegExp(r'(\(?\d{2}\)?\s)?(\d{4,5}\-\d{4})');
    return regex.hasMatch(phoneNumber);
  }

  bool validateZipCode(String zipCode) {
    RegExp regex = RegExp(r'^\d{5}-\d{3}$');
    return regex.hasMatch(zipCode);
  }

  Future<void> save(BuildContext context) async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    var customer = Customer(
      id: _customer?.id ?? null,
      representativeId: Settings.instance.representativeId!,
      cityId: city!.id,
      groupId: group?.id,
      regionId: region?.id,
      socialName: socialNameController.text,
      fantasyName: fantasyNameController.text,
      document: documentController.text,
      estateRegistration: estateRegistrationController.text,
      phone: phoneNumberController.text,
      email: emailAddressController.text,
      cityName: city!.name,
      uf: estate!.uf,
      zipCode: zipCodeController.text,
      address: addressController.text,
      addressNumber: addressNumberController.text,
      addressComplement: complementController.text,
      neighborhood: neighbornhoodController.text,
      note: noteController.text,
      priceListCode: 0,
      synced: false,
    );

    if (customer.id == null)
      await createCustomer(context, customer);
    else
      await updateCustomer(context, customer);
  }

  Future<void> createCustomer(BuildContext context, Customer customer) async {
    final response = await FutureProgressDialogWidget.show(
        context, createCustomerOnApi(customer)) as PostCustomerResponse;

    if (response.status) {
      customer = customer.copyWith(customerId: response.id, synced: true);
      await CustomerRepository.instance.insert(customer);

      await AlertDialogWidget.show(
          context: context,
          title: 'Cadastro de cliente',
          message: 'Cliente salvo com sucesso',
          positiveActionLabel: 'Ok',
          positiveAction: () => Navigator.pop(context));
    } else {
      await AlertDialogWidget.show(
          context: context,
          title: 'Oops',
          message: '${response.message}.\n${response.details}',
          positiveActionLabel: 'Ok',
          positiveAction: () => Navigator.pop(context));
    }

    if (response.status) Navigator.pop(context);
  }

  Future<void> updateCustomer(BuildContext context, Customer customer) async {
    await CustomerRepository.instance.update(customer);
    // TODO: chamada na api para atualizar cadastro do cliente
    Navigator.pop(context);
  }

  Future<PostCustomerResponse> createCustomerOnApi(Customer customer) async {
    final data = {
      'nome': customer.socialName,
      'nome_fantasia': customer.fantasyName,
      'cnpj_cpf': (customer.document ?? '').replaceAll(RegExp(r'\D'), ''),
      'insc_estadual': customer.estateRegistration,
      'fone': (customer.phone ?? '').replaceAll(RegExp(r'\D'), ''),
      'email': customer.email,
      'cep': (customer.zipCode ?? '').replaceAll(RegExp(r'\D'), ''),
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
