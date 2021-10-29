import 'package:bis/apis/app/app_api.dart';
import 'package:bis/shared/settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  mockSettings() {
    Settings.instance.updateWith(
      host: 'http://natuflores.minhaempresa.tv',
      port: '8082',
      representativeId: 25,
      token:
          'eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJpZF9yZXAiOiIyNSJ9.-fusLToYqwEW6zMU_3iMTThY3vLz6mqfws2QxKPIG3A',
    );
  }

  test('Login', () async {
    mockSettings();
    var response = await AppApi.instance.login('43', '30059');
    expect(response.success, true);
    expect(response.token, isNotEmpty);

    response = await AppApi.instance.login('43', 'whrong_password');
    expect(response.success, false);
    expect(response.message, isNotEmpty);
  });

  test('GET Regiões', () async {
    mockSettings();
    var response = await AppApi.instance.getRegions();
    expect(response, isNotEmpty);
  });

  test('GET Grupos', () async {
    mockSettings();
    var response = await AppApi.instance.getGroups();
    expect(response, isNotEmpty);
  });

  test('GET Estados', () async {
    mockSettings();
    var response = await AppApi.instance.getEstates();
    expect(response, isNotEmpty);
  });

  test('GET Cidades', () async {
    mockSettings();

    var response = await AppApi.instance.getCities();
    expect(response, isNotEmpty);
  });

  test('GET Clientes', () async {
    mockSettings();
    var response = await AppApi.instance.getCustomers();
    expect(response, isNotEmpty);
  });

  test('GET Famílias Produtos', () async {
    mockSettings();
    var response = await AppApi.instance.getProductFamilies();
    expect(response, isNotEmpty);
  });

  test('GET Produtos', () async {
    mockSettings();
    var response = await AppApi.instance.getProducts(companyUnitId: 1);
    expect(response, isNotEmpty);
  });

  test('GET Marcas Produtos', () async {
    mockSettings();
    var response = await AppApi.instance.getProductBrands();
    expect(response, isNotEmpty);
  });

  test('GET Tabela de Preços', () async {
    mockSettings();
    var response = await AppApi.instance.getPriceLists();
    expect(response, isNotEmpty);
  });

  test('GET Tabela de Preços Clientes', () async {
    mockSettings();
    var response = await AppApi.instance.getCustomerPriceList();
    expect(response.statusCode, 200);
  });

  test('GET Condições de Pagamento', () async {
    mockSettings();
    var response = await AppApi.instance.getPaymentTerms();
    expect(response, isNotEmpty);
  });

  test('GET Condições de Pagamento Clientes', () async {
    mockSettings();
    var response = await AppApi.instance.getCustomerPaymentTerms();
    expect(response.statusCode, 200);
    expect(response.items, isNotEmpty);
  });

  test('GET Unidades', () async {
    mockSettings();
    var response = await AppApi.instance.getCompanyUnits();
    expect(response, isNotEmpty);
  });

  test('POST Cliente', () async {
    mockSettings();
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
