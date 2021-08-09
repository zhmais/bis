import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bis/apis/app/app_api.dart';

class GetCustomers {
  static Future<List<CustomerResponse>> execute(
      AppApi api, int representativeId) async {
    // TODO: salvar id do representante em chared preferences no login e usar aqui
    // final representativeId = 825;

    final headers = {'token': api.token};
    final uri = Uri.parse(
        '${api.environment['host']}/clientes?id_rep=$representativeId');

    final response = await http
        .get(uri, headers: headers)
        .timeout(api.timeout)
        .catchError((e) {
      throw e;
    });

    if (response.statusCode != 200) {
      throw Exception(
          'Customers call failed (${response.statusCode}): ${response.body}');
    }

    return (jsonDecode(response.body) as List<dynamic>)
        .map((e) => CustomerResponse.fromJson(e))
        .toList();
  }
}

class CustomerResponse {
  final int id;
  final int representativeId;
  final int groupId;
  final int regionId;
  final int cityId;
  final String name;
  final String document;
  final String zipCode;
  final String logradouro;
  final String addressNumber;
  final String addressComplement;
  final String note;
  CustomerResponse(
      {required this.id,
      required this.representativeId,
      required this.groupId,
      required this.regionId,
      required this.cityId,
      required this.name,
      required this.document,
      required this.zipCode,
      required this.logradouro,
      required this.addressNumber,
      required this.addressComplement,
      required this.note});

  factory CustomerResponse.fromJson(dynamic json) {
    return CustomerResponse(
        id: int.parse(json['id']),
        representativeId: int.parse(json['id_rep']),
        groupId: int.parse(json['id_grupo']),
        regionId: int.parse(json['id_regiao']),
        cityId: int.parse(json['id_municipio']),
        name: json['nome'],
        document: json['cnpj_cpf'],
        zipCode: json['cep'],
        logradouro: json['logradouro'],
        addressNumber: json['numero'],
        addressComplement: json['complemento'],
        note: json['observacao']);
  }
}
