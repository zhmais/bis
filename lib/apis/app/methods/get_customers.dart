import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bis/apis/app/app_api.dart';

class GetCustomers {
  static Future<List<GetCustomerResponse>> execute(
      {required AppApi api}) async {
    final settings = await api.settings;
    final user = await api.user;

    final port = settings.port.isEmpty ? '' : ':${settings.port}';
    final url =
        '${settings.host}$port/bis_painel/api/clientes?id_rep=${user.representativeId}';
    final uri = Uri.parse(url);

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
  final int? groupId;
  final int? regionId;
  final int cityId;
  final String socialName;
  final String fantasyName;
  final String? document;
  final String? estateRegistration;
  final String? phone;
  final String? email;
  final String cityName;
  final String uf;
  final String? zipCode;
  final String address;
  final String? addressNumber;
  final String? addressComplement;
  final String neighborhood;
  final String? note;
  GetCustomerResponse({
    required this.customerId,
    required this.representativeId,
    required this.groupId,
    required this.regionId,
    required this.cityId,
    required this.socialName,
    required this.fantasyName,
    required this.document,
    required this.estateRegistration,
    required this.phone,
    required this.email,
    required this.cityName,
    required this.uf,
    required this.zipCode,
    required this.address,
    required this.addressNumber,
    required this.addressComplement,
    required this.neighborhood,
    required this.note,
  });

  factory GetCustomerResponse.fromJson(dynamic json) {
    return GetCustomerResponse(
      customerId: int.parse(json['id']),
      representativeId: int.parse(json['id_rep']),
      groupId: json['id_grupo'] != null ? int.tryParse(json['id_grupo']) : null,
      regionId: json['id_regiao'] != null ? int.parse(json['id_regiao']) : null,
      cityId: int.parse(json['id_municipio']),
      socialName: json['nome'].toString().trim(),
      fantasyName: json['nome_fantasia'].toString().trim(),
      document: json['cnpj_cpf'] as String?,
      estateRegistration: json['insc_estadual'] as String?,
      phone: json['fone'] as String?,
      email: json['email'] as String?,
      cityName: json['nome_municipio'].toString().trim(),
      uf: json['uf'],
      zipCode: json['cep'] as String?,
      address: json['logradouro'].toString().trim(),
      addressNumber: json['numero'] as String?,
      addressComplement: json['complemento'] as String?,
      neighborhood: json['bairro'].toString().trim(),
      note: json['observacao'] as String?,
    );
  }
}
