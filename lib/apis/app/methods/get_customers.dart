import 'dart:convert';
import 'package:bis/apis/app/app_api.dart';
import 'package:bis/apis/app/bis_http.dart';

class GetCustomers {
  static Future<List<GetCustomerResponse>> execute({required AppApi api}) async {
    final url = '${api.host}${api.port}/bis_painel/api/clientes?id_rep=${api.representativeId}';
    final uri = Uri.parse(url);

    final response = await BisHttp.get(uri, headers: {'token': api.token}).timeout(api.timeout).catchError((e) {
          throw e;
        });

    if (response.statusCode != 200) {
      throw Exception('GET /clientes call failed (${response.statusCode}): ${response.body}');
    }

    return (jsonDecode(response.body) as List<dynamic>).map((e) => GetCustomerResponse.fromJson(e)).toList();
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
  final int? priceListCode;
  final String? grupoCondicao;
  final String? grupoDescParc;
  final int? quantTitlesDelay;
  final int? quantTitlesAlert;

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
    required this.priceListCode,
    required this.grupoCondicao,
    required this.grupoDescParc,
    required this.quantTitlesDelay,
    required this.quantTitlesAlert,
  });

  factory GetCustomerResponse.fromJson(dynamic json) {
    final socialName = _jsonString(json, const ['nome', 'razao_social', 'razaosocial']);
    final fantasyName = _jsonString(json, const [
      'nome_fantasia',
      'fantasia',
      'nome_abrev',
      'nomeparc',
    ]);
    return GetCustomerResponse(
      customerId: int.parse(json['id'].toString()),
      representativeId: int.parse(json['id_rep'].toString()),
      groupId: json['id_grupo'] != null ? int.tryParse(json['id_grupo'].toString()) : null,
      regionId: json['id_regiao'] != null ? int.parse(json['id_regiao'].toString()) : null,
      cityId: int.parse(json['id_municipio'].toString()),
      socialName: socialName,
      fantasyName: _distinctFantasyName(socialName, fantasyName),
      document: _jsonString(json, const ['cnpj_cpf'], allowEmpty: true),
      estateRegistration: _jsonString(json, const ['insc_estadual'], allowEmpty: true),
      phone: _jsonString(json, const ['fone'], allowEmpty: true),
      email: _jsonString(json, const ['email', 'emailnfe', 'email_nfe', 'e_mail'], allowEmpty: true),
      cityName: _jsonString(json, const ['nome_municipio']),
      uf: _jsonString(json, const ['uf']),
      zipCode: _jsonString(json, const ['cep'], allowEmpty: true),
      address: _jsonString(json, const ['logradouro']),
      addressNumber: _jsonString(json, const ['numero'], allowEmpty: true),
      addressComplement: _jsonString(json, const ['complemento'], allowEmpty: true),
      neighborhood: _jsonString(json, const ['bairro']),
      note: _jsonString(json, const ['observacao', 'observacoes', 'obs'], allowEmpty: true),
      priceListCode: json['id_tabela'] == null ? 0 : int.tryParse(json['id_tabela'].toString()) ?? 0,
      grupoCondicao: json['grupo_condicao'] == null ? '' : json['grupo_condicao'].toString(),
      grupoDescParc: json['grupo_desc_parc'] == null ? '' : json['grupo_desc_parc'].toString(),
      quantTitlesDelay: json['qtd_titulos_atraso'] == null ? 0 : int.tryParse(json['qtd_titulos_atraso'].toString()) ?? 0,
      quantTitlesAlert: json['qtd_titulos_alerta'] == null ? 0 : int.tryParse(json['qtd_titulos_alerta'].toString()) ?? 0,
    );
  }
}

String _jsonString(dynamic json, List<String> keys, {bool allowEmpty = false}) {
  if (json is! Map) return '';
  final map = <String, dynamic>{};
  json.forEach((key, value) {
    map[key.toString().toLowerCase()] = value;
  });
  for (final key in keys) {
    if (!map.containsKey(key.toLowerCase())) continue;
    final value = map[key.toLowerCase()];
    if (value == null) continue;
    final text = value.toString().trim();
    if (text.isEmpty || text.toLowerCase() == 'null') continue;
    return text;
  }
  return allowEmpty ? '' : '';
}

String _distinctFantasyName(String socialName, String fantasyName) {
  if (fantasyName.isEmpty) return '';
  if (socialName.isNotEmpty &&
      fantasyName.toUpperCase() == socialName.toUpperCase()) {
    return '';
  }
  return fantasyName;
}
