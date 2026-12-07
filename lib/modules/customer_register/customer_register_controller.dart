import 'package:universal_io/io.dart';
import 'package:bis/apis/app/app_api.dart';
import 'package:bis/apis/app/methods/post_customer.dart';
import 'package:bis/apis/network/methods/get_cep.dart';
import 'package:bis/apis/network/methods/get_customer.dart';
import 'package:bis/apis/network/nework_api.dart';
import 'package:bis/database/repositories/city_repository.dart';
import 'package:bis/database/repositories/customer_price_list_repository.dart';
import 'package:bis/database/repositories/customer_repository.dart';
import 'package:bis/database/repositories/estate_repository.dart';
import 'package:bis/database/repositories/group_repository.dart';
import 'package:bis/database/repositories/region_repository.dart';
import 'package:bis/modules/customer_search/customer_search_arguments.dart';
import 'package:bis/shared/cache/cache_controller.dart';
import 'package:bis/shared/models/city.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/models/estate.dart';
import 'package:bis/shared/models/group.dart';
import 'package:bis/shared/models/region.dart';
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/utils/form_scroll.dart';
import 'package:bis/shared/utils/user_facing_error.dart';
import 'package:bis/shared/widgets/alert_dialog/alert_dialog_widget.dart';
import 'package:bis/shared/widgets/future_progress_dialog/future_progress_dialog_widget.dart';
import 'package:brasil_fields/brasil_fields.dart';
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
  String? photoPath01;
  String? photoPath02;

  bool get hasPhoto01 => photoPath01 != null;
  File get photo01 => File(photoPath01!);

  bool get hasPhoto02 => photoPath02 != null;
  File get photo02 => File(photoPath02!);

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
  String? lastCpfCnpj;

  String _safeText(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }

  String _digitsOrEmpty(dynamic value) {
    final raw = _safeText(value).trim();
    if (raw.isEmpty) return '';
    try {
      return UtilBrasilFields.removeCaracteres(raw);
    } catch (_) {
      return raw;
    }
  }

  Future<bool> init(Customer? customer) async {
    try {
      await CacheController.instance.ensureReferenceData();
      estates = await EstateRepository.instance.all();
      groups = await GroupRepository.instance.all();
      regions = await RegionRepository.instance.all();

      if (customer != null) {
        _customer = customer;
        await loadCustomer();
      }
    } catch (e, st) {
      debugPrint('CustomerRegister init failed: $e\n$st');
    }

    canEdit = customer == null;
    return true;
  }

  String? socialNameValidator(String? value) => value?.isEmpty ?? true ? 'Este campo é obrigatório' : null;

  String? fantasyNameValidator(String? value) => value?.isEmpty ?? true ? 'Este campo é obrigatório' : null;

  String? documentValidator(String? value) {
    if (value?.isEmpty ?? true) {
      return 'Este campo é obrigatório';
    } else {
      value = UtilBrasilFields.removeCaracteres(value ?? '');
      if (value.length == 14) {
        final valid = UtilBrasilFields.isCNPJValido(value);
        return valid ? null : 'CNPJ Inválido';
      } else if (value.length == 11) {
        final valid = UtilBrasilFields.isCPFValido(value);
        return valid ? null : 'CPF Inválido';
      } else {
        return 'Valor inválido';
      }
    }
  }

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

  String? addressValidator(String? value) => value?.isEmpty ?? true ? 'Este campo é obrigatório' : null;

  String? addressNumberValidator(String? value) => value?.isEmpty ?? true ? 'Este campo é obrigatório' : null;

  String? complementValidator(String? value) => value?.isEmpty ?? true ? 'Este campo é obrigatório' : null;

  String? neighborhoodValidator(String? value) => value?.isEmpty ?? true ? 'Este campo é obrigatório' : null;

  String? estateValidator(Estate? value) => value == null ? 'Este campo é obrigatório' : null;

  String? cityValidator(City? value) => value == null ? 'Este campo é obrigatório' : null;

  Future<void> loadCustomer() async {
    socialNameController.text = _safeText(customer.socialName);
    final fantasy = _safeText(customer.fantasyName);
    fantasyNameController.text =
        fantasy.isNotEmpty && fantasy.toUpperCase() != socialNameController.text.toUpperCase()
            ? fantasy
            : '';
    estateRegistrationController.text = _safeText(customer.estateRegistration);
    emailAddressController.text = _safeText(customer.email);
    addressController.text = _safeText(customer.address);
    addressNumberController.text = _safeText(customer.addressNumber);
    complementController.text = _safeText(customer.addressComplement);
    neighbornhoodController.text = _safeText(customer.neighborhood);
    noteController.text = _safeText(customer.note);

    city = await CityRepository.instance.findById(customer.cityId);
    cityController.text = city?.name ?? _safeText(customer.cityName);

    final uf = city?.uf ?? _safeText(customer.uf);
    if (uf.isNotEmpty) {
      estate = await EstateRepository.instance.findByUf(uf);
      estateController.text = estate?.name ?? uf;
    }

    if (estate != null) {
      cities = await CityRepository.instance.findByUf(estate!.uf);
    }

    try {
      group = groups.singleWhere((element) => element.id == customer.groupId);
      groupController.text = group?.name ?? '';
    } catch (e) {
      group = null;
    }

    try {
      region = regions.singleWhere((element) => element.regionId == customer.regionId);
      regionController.text = region?.name ?? '';
    } catch (e) {
      region = null;
    }

    if (customer.addressNumber == 'SN' ||
        customer.addressNumber == '' ||
        customer.addressNumber == null) {
      addressNoNumber = true;
    }

    documentController.text = _digitsOrEmpty(customer.document);
    try {
      if (documentController.text.length == 14 &&
          UtilBrasilFields.isCNPJValido(documentController.text)) {
        documentController.text = UtilBrasilFields.obterCnpj(documentController.text);
      } else if (documentController.text.length == 11 &&
          UtilBrasilFields.isCPFValido(documentController.text)) {
        documentController.text = UtilBrasilFields.obterCpf(documentController.text);
      }
    } catch (_) {}

    phoneNumberController.text = _digitsOrEmpty(customer.phone);
    try {
      if (phoneNumberController.text.length == 10 ||
          phoneNumberController.text.length == 11) {
        phoneNumberController.text = UtilBrasilFields.obterTelefone(
          phoneNumberController.text,
          ddd: true,
          mascara: true,
        );
      }
    } catch (_) {}

    zipCodeController.text = _digitsOrEmpty(customer.zipCode);
    try {
      if (zipCodeController.text.length == 8) {
        zipCodeController.text = UtilBrasilFields.obterCep(zipCodeController.text);
      }
    } catch (_) {}
  }

  void toggleAddressNoNumber(bool noNumber) {
    addressNoNumber = noNumber;
    if (noNumber) {
      addressNumberController.text = 'SN';
    } 
    else {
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
    final result = await Navigator.pushNamed(context, '/search_estate') as Estate?;
    if (result == null) return;

    if (estate != result) {
      city = null;
      cityController.text = '';
    }

    estate = result;
    estateController.text = estate!.name;
  }

  Future<void> searchCity(BuildContext context) async {
    final result = await Navigator.pushNamed(context, '/search_city', arguments: estate?.uf) as City?;
    if (result == null) return;

    city = result;
    cityController.text = city!.name;
  }

  Future<void> searchGroup(BuildContext context) async {
    final result = await Navigator.pushNamed(context, '/search_group') as Group?;
    if (result == null) return;

    group = result;
    groupController.text = group!.name;
  }

  Future<void> searchRegion(BuildContext context) async {
    final result = await Navigator.pushNamed(context, '/search_region') as Region?;
    if (result == null) return;

    region = result;
    regionController.text = region!.name;
  }

  bool validatePhoneNumber(String phoneNumber) {
    RegExp regex = RegExp(r'(\(?\d{2}\)?\s)?(\d{4,5}\-\d{4})');
    return regex.hasMatch(phoneNumber);
  }

  bool validateZipCode(String zipCode) {
    RegExp regex = RegExp(r'^\d{2}.\d{3}-\d{3}$');
    return regex.hasMatch(zipCode);
  }

  Future<void> save(BuildContext context) async {
    final valid = await validateFormAndReveal(formKey);
    if (!valid) return;

    var customer = Customer(
      customerId: null,
      id: _customer?.id ?? null,
      representativeId: Settings.instance.representativeId!,
      cityId: city!.id,
      groupId: group?.id,
      regionId: region?.regionId,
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
      grupoCondicao: '',
      grupoDescParc: '',
      quantTitlesAlert: 0,
      quantTitlesDelay: 0,
    );

    if (customer.id == null)
      await createCustomer(context, customer);
    else
      await updateCustomer(context, customer);
  }

  Future<void> cancel(BuildContext context) async {
    AlertDialogWidget.show(
      context: context,
      title: '🚫 Descartar Cadastro',
      message: 'Confirma que deseja descartar o cadastro do cliente?\n\nAs informações inseridas até aqui não serão salvas.',
      negativeActionLabel: '✅ Sim',
      negativeAction: () => Navigator.pushNamedAndRemoveUntil(context, '/search_customer', ModalRoute.withName('/home'), arguments: CustomerSearchArguments(onSelectPushToRoute: '/customer_register')),
      positiveActionLabel: '❌ Não',
      positiveAction: () => Navigator.pop(context),
    );
  }

  Future<void> createCustomer(BuildContext context, Customer customer) async {
    final response = await FutureProgressDialogWidget.show(context, createCustomerOnApi(customer)) as PostCustomerResponse;

    if (response.status) {
      customer = customer.copyWith(customerId: response.id, synced: true);
      await CustomerRepository.instance.insert(customer);

      if (photoPath01 != '' && photoPath01 != null) {
        final responseImage1 = await AppApi.instance.sendImage(context, response.id.toString(), 'C', 'Anexo_cadastro_1.jpg', photoPath01!);

        if (responseImage1.status == false) {
          await AlertDialogWidget.show(
            context: context,
            title: '🚫 Oops',
            message: UserFacingError.combine(
              message: responseImage1.message,
              details: responseImage1.details,
              fallback: UserFacingError.imageSendFailed,
            ),
            positiveActionLabel: '✅ OK',
            positiveAction: () => Navigator.pop(context),
          );
          return;
        }
      }

      if (photoPath02 != '' && photoPath02 != null) {
        final responseImage2 = await AppApi.instance.sendImage(context, response.id.toString(), 'C', 'Anexo_cadastro_2.jpg', photoPath02!);

        if (responseImage2.status == false) {
          await AlertDialogWidget.show(
            context: context,
            title: '🚫 Oops',
            message: UserFacingError.combine(
              message: responseImage2.message,
              details: responseImage2.details,
              fallback: UserFacingError.imageSendFailed,
            ),
            positiveActionLabel: '✅ OK',
            positiveAction: () => Navigator.pop(context),
          );
          return;
        }
      }

      await AlertDialogWidget.show(context: context, title: '📋 Cadastro de cliente', message: 'Cliente salvo com sucesso\n\nCódigo: ${response.id}', positiveActionLabel: '✅ OK', positiveAction: () => Navigator.pop(context));

      if (!context.mounted) return;

      // Atualiza cache ainda nesta tela (evita Navigator.pop, que dispara o PopScope de "Descartar")
      await FutureProgressDialogWidget.show(context, _updateCustomers(), message: 'Etapa: 1/2\nAtualizado clientes...');
      await FutureProgressDialogWidget.show(context, _updateCustomerPriceLists(), message: 'Etapa: 2/2\nAtualizado tabelas de preços clientes...');

      if (!context.mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/search_customer',
        ModalRoute.withName('/home'),
        arguments: CustomerSearchArguments(onSelectPushToRoute: '/customer_register'),
      );
    } else {
      await AlertDialogWidget.show(
        context: context,
        title: '🚫 Oops',
        message: UserFacingError.combine(
          message: response.message,
          details: response.details,
          fallback: UserFacingError.customerSaveFailed,
        ),
        positiveActionLabel: '✅ OK',
        positiveAction: () => Navigator.pop(context),
      );
    }
  }

  _updateCustomers() async{
    final customers = await AppApi.instance.getCustomers();
    await CustomerRepository.instance.batchUpdateData(customers);
  }
  
  _updateCustomerPriceLists() async{
    final customerPriceList = await AppApi.instance.getCustomerPriceList();
    await CustomerPriceListRepository.instance.batchUpdateData(customerPriceList.items);
  }

  Future<void> updateCustomer(BuildContext context, Customer customer) async {
    await CustomerRepository.instance.update(customer);
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/search_customer',
      ModalRoute.withName('/home'),
      arguments: CustomerSearchArguments(onSelectPushToRoute: '/customer_register'),
    );
  }

  Future<PostCustomerResponse> createCustomerOnApi(Customer customer) async {
    final data = <String, dynamic>{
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
      'id_rep': customer.representativeId,
    };
    data.removeWhere((_, value) => value == null);
    return await AppApi.instance.postCustomer(data);
  }

  Future<bool> alertConfirm(BuildContext context) async {
    return await showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) {
        return AlertDialogWidget(
          title: '📷 Foto',
          message: 'Deseja remover esta foto?',
          positiveActionLabel: '✅ SIM',
          positiveAction: () => Navigator.pop(context, true),
          negativeActionLabel: '❌ NÃO',
          negativeAction: () => Navigator.pop(context, false),
        );
      },
    );
  }

  //Take Photo
  Future<void> takePhoto(BuildContext context) async {
    final photoPath = await Navigator.of(context).pushNamed<dynamic>('/take_photo');
    if (photoPath == null) return;

    if (!hasPhoto01) {
      photoPath01 = photoPath;
    } else {
      photoPath02 = photoPath;
    }
  }

  //Get customer API
  Future<void> getCustomer(String value) async {    
    value = UtilBrasilFields.removeCaracteres(value.toString());

    if (value.length < 14 || lastCpfCnpj == value) {
      return;
    }
    lastCpfCnpj = value;

    GetCustomerResponse response = await NetworkApi.instance.getCustomer(UtilBrasilFields.removeCaracteres(value));

    if (response.statusCode == 200) {
      CustomerResponse? data = response.customer;
      if (data == null) return;
      //Razão social
      socialNameController.text = data.nome ?? '';

      final fantasia = (data.fantasia ?? '').trim();
      fantasyNameController.text =
          fantasia.isNotEmpty && fantasia.toUpperCase() != socialNameController.text.toUpperCase()
              ? fantasia
              : '';

      //Telefone
      phoneNumberController.text = data.telefone != null ? UtilBrasilFields.removeCaracteres(data.telefone.toString()) : '';
      if (phoneNumberController.text != '') {
        final digits = phoneNumberController.text.replaceAll(RegExp(r'\D'), '');
        // API às vezes devolve telefone com zeros à direita; usa só DDD+número.
        final normalized = digits.length > 11 ? digits.substring(0, 11) : digits;
        if (normalized.length == 10 || normalized.length == 11) {
          phoneNumberController.text =
              UtilBrasilFields.obterTelefone(normalized, ddd: true, mascara: true);
        } else {
          phoneNumberController.text = normalized;
        }
      }

      //Email
      emailAddressController.text = data.email!;

      //Cep
      zipCodeController.text = data.cep != null ? UtilBrasilFields.removeCaracteres(data.cep.toString()) : '';
      if (zipCodeController.text != '') {
        zipCodeController.text = UtilBrasilFields.obterCep(zipCodeController.text);
      }

      //Logradouro
      addressController.text = data.logradouro!;

      //Número
      addressNumberController.text = data.numero!;            
      if (addressNumberController.text != '' && addressNumberController.text != 'SN') {
        toggleAddressNoNumber(false);
      }
      else {
        toggleAddressNoNumber(true);
      }

      //Complemento
      complementController.text = data.complemento!;

      //Bairro
      neighbornhoodController.text = data.bairro!;

      //Carrega CEP
      getCEP(zipCodeController.text);
    }
  }

  //GET CEP Api
  Future<void> getCEP(String value) async {  
    value = UtilBrasilFields.removeCaracteres(value.toString());
    GetCEPResponse response = await NetworkApi.instance.getCEP(value);

    if (response.statusCode == 200) {
      CepResponse? data = response.cep;

      //Estado
      estate = estates.singleWhere((element) => element.uf == data!.uf);
      estateController.text = estate?.name ?? '';

      //Cidade
      cities = await CityRepository.instance.findByUf(estate!.uf);
      city = await CityRepository.instance.findByIbge(data!.ibge!);
      cityController.text = city?.name ?? '';

      //Logradouro
      addressController.text = addressController.text != '' ? addressController.text : data.logradouro!;

      //Bairro
      neighbornhoodController.text = neighbornhoodController.text != '' ? neighbornhoodController.text : data.bairro!;
    }
  }
}
