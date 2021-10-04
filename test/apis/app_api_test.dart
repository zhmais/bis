import 'dart:convert';

import 'package:bis/apis/app/app_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  mockSharedPreferences() {
    SharedPreferences.setMockInitialValues({
      'user': jsonEncode({
        'representativeId': '5',
        'token':
            'eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJpZF9yZXAiOiI1In0.VhmYuDWknA9neYqL9tddOzLW1pmwLo2Lok1G4c2yMY4',
      }),
    });
  }

  test('Login', () async {
    var response = await AppApi.instance.login('5', '5');
    expect(response.success, true);
    expect(response.token, isNotEmpty);

    response = await AppApi.instance.login('5', 'whrong_password');
    expect(response.success, false);
    expect(response.message, isNotEmpty);
  });

  test('GET Regiões', () async {
    mockSharedPreferences();
    var response = await AppApi.instance.getRegions();
    expect(response, isNotEmpty);
  });

  test('GET Grupos', () async {
    mockSharedPreferences();
    var response = await AppApi.instance.getGroups();
    expect(response, isNotEmpty);
  });

  test('GET Estados', () async {
    mockSharedPreferences();
    var response = await AppApi.instance.getEstates();
    expect(response, isNotEmpty);
  });

  test('GET Cidades', () async {
    mockSharedPreferences();

    var response = await AppApi.instance.getCities();
    expect(response, isNotEmpty);
  });

  test('GET Clientes', () async {
    mockSharedPreferences();
    var response = await AppApi.instance.getCustomers();
    expect(response, isNotEmpty);
  });

  test('GET Famílias Produtos', () async {
    mockSharedPreferences();
    var response = await AppApi.instance.getProductFamilies();
    expect(response, isNotEmpty);
  });

  test('GET Produtos', () async {
    mockSharedPreferences();
    var response = await AppApi.instance.getProducts(companyUnitId: 1);
    expect(response, isNotEmpty);
  });

  test('GET Marcas Produtos', () async {
    mockSharedPreferences();
    var response = await AppApi.instance.getProductBrands();
    expect(response, isNotEmpty);
  });

  test('GET Tabela de Preços', () async {
    mockSharedPreferences();
    var response = await AppApi.instance.getPriceLists();
    expect(response, isNotEmpty);
  });

  test('GET Condições de Pagamento', () async {
    mockSharedPreferences();
    var response = await AppApi.instance.getPaymentTerms();
    expect(response, isNotEmpty);
  });

  test('GET Unidades', () async {
    mockSharedPreferences();
    var response = await AppApi.instance.getCompanyUnits();
    expect(response, isNotEmpty);
  });

  test('POST Cliente', () async {
    mockSharedPreferences();
    final data = {
      "nome": "teste Marcos",
      "nome_fantasia": "teste Marcos",
      "cnpj_cpf": "01002495156",
      "insc_estadual": "123",
      "fone": "62999443232",
      "email": "marcos@mail.com",
      "cep": "74650360",
      "logradouro": "rua r",
      "numero": "SN",
      "complemento": "compl",
      "bairro": "setor",
      "id_municipio": 4,
      "id_grupo": 72,
      "id_regiao": 6,
      "observacao": "obs",
      "id_rep": 5
    };

    var response = await AppApi.instance.postCustomer(data);
    expect(response, greaterThanOrEqualTo(1));
  });

  test('EPOCH time', () async {
    final now = DateTime.now();
    final nowMillisecondsEpoch = now.millisecondsSinceEpoch;
    final nowFromEpoch =
        DateTime.fromMillisecondsSinceEpoch(nowMillisecondsEpoch);

    expect(nowFromEpoch, equals(now));
  });
}
