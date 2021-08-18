import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bis/apis/app/app_api.dart';

class GetCustomers {
  static Future<List<GetCustomerResponse>> execute(
      {required AppApi api}) async {
    final user = await api.user;

    final uri = Uri.parse(
        '${api.environment['host']}/clientes?id_rep=${user.representativeId}');
    final response = await http
        .get(uri, headers: {'token': user.token})
        .timeout(api.timeout)
        .catchError((e) {
          throw e;
        });

    if (response.statusCode != 200) {
      throw Exception(
          'GET /clientes call failed (${response.statusCode}): ${response.body}');
    }

    return (jsonDecode(response.body) as List<dynamic>)
        .map((e) => GetCustomerResponse.fromJson(e))
        .toList();
  }
}

class GetCustomerResponse {
  final int customerId;
  final int representativeId;
  final int groupId;
  final int regionId;
  final int cityId;
  final String socialName;
  final String fantasyName;
  final String document;
  final String zipCode;
  final String address;
  final String addressNumber;
  final String addressComplement;
  final String neighborhood;
  final String note;
  GetCustomerResponse(
      {required this.customerId,
      required this.representativeId,
      required this.groupId,
      required this.regionId,
      required this.cityId,
      required this.socialName,
      required this.fantasyName,
      required this.document,
      required this.zipCode,
      required this.address,
      required this.addressNumber,
      required this.addressComplement,
      required this.neighborhood,
      required this.note});

  factory GetCustomerResponse.fromJson(dynamic json) {
    return GetCustomerResponse(
        customerId: int.parse(json['id']),
        representativeId: int.parse(json['id_rep']),
        groupId: int.parse(json['id_grupo']),
        regionId: int.parse(json['id_regiao']),
        cityId: int.parse(json['id_municipio']),
        socialName: json['nome'].toString().trim(),
        fantasyName: json['nome_fantasia'].toString().trim(),
        document: json['cnpj_cpf'],
        zipCode: json['cep'],
        address: json['logradouro'].toString().trim(),
        addressNumber: json['numero'],
        addressComplement: json['complemento'],
        neighborhood: json['bairro'].toString().trim(),
        note: json['observacao']);
  }
}
