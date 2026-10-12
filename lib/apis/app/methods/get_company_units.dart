import 'dart:convert';
import 'package:bis/apis/app/bis_http.dart';
import 'package:bis/apis/app/app_api.dart';

class GetCompanyUnits {
  static Future<List<GetCompanyUnitResponse>> execute({required AppApi api}) async {
    final url = '${api.host}${api.port}/bis_painel/api/empresas';
    final uri = Uri.parse(url);

    final response = await BisHttp.get(uri, headers: {'token': api.token}).timeout(api.timeout).catchError((e) {
          throw e;
        });

    if (response.statusCode != 200) {
      throw Exception('GET /unidades call failed (${response.statusCode}): ${response.body}');
    }

    return (jsonDecode(response.body) as List<dynamic>).map((e) => GetCompanyUnitResponse.fromJson(e)).toList();
  }
}

class GetCompanyUnitResponse {
  final int id;
  final String socialName;
  final String fantasyName;
  final String document;
  final String city;
  final String uf;
  GetCompanyUnitResponse({
    required this.id,
    required this.socialName,
    required this.fantasyName,
    required this.document,
    required this.city,
    required this.uf,
  });

  factory GetCompanyUnitResponse.fromJson(Map<String, dynamic> json) {
    return GetCompanyUnitResponse(
      id: int.parse(json['id_empresa']),
      socialName: json['razao_social'].toString().trim(),
      fantasyName: json['nome_fantasia'].toString().trim(),
      document: json['cnpj'],
      city: json['nome_municipio'],
      uf: json['uf'],
    );
  }
}
