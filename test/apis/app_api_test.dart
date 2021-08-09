import 'package:bis/apis/app/app_api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Login', () async {
    final api = AppApi();

    var response = await api.login('825', '123456');
    expect(response.success, true);
    expect(response.token, isNotEmpty);

    response = await api.login('825', 'whrong_password');
    expect(response.success, false);
    expect(response.message, isNotEmpty);
  });

  test('GET Regiões', () async {
    final api = AppApi();

    var response = await api.getRegions();
    expect(response, isNotEmpty);
  });

  test('GET Grupos', () async {
    final api = AppApi();

    var response = await api.getGroups();
    expect(response, isNotEmpty);
  });

  test('GET Estados', () async {
    final api = AppApi();

    var response = await api.getGroups();
    expect(response, isNotEmpty);
  });

  test('GET Cidades', () async {
    final api = AppApi();

    final uf = 'SP';
    var response = await api.getCities(uf);
    expect(response, isNotEmpty);
  });

  test('GET Clientes', () async {
    final api = AppApi();

    var representativeId = 825;
    var response = await api.getCustomers(representativeId);
    expect(response, isNotEmpty);

    representativeId = -1;
    response = await api.getCustomers(representativeId);
    expect(response, isEmpty);
  });

  test('POST Cliente', () async {
    final api = AppApi();

    final data = {
      "nome": "cliente teste",
      "nome_fantasia": "cliente nome fantasia teste",
      "cnpj_cpf": "93794563000180",
      "cep": "74650360",
      "logradouro": "rua r1",
      "numero": "SN",
      "complemento": "qd 1 lt 88",
      "bairro": "bairro teste",
      "id_municipio": 1,
      "id_grupo": 2,
      "id_regiao": 3,
      "observacao": "TESTE 000001"
    };

    var response = await api.postCustomer(data);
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
