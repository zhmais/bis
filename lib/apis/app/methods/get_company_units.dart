import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bis/apis/app/app_api.dart';

class GetCompanyUnits {
  static Future<List<GetCompanyUnitResponse>> execute(
      {required AppApi api}) async {
    final settings = await api.settings;
    final user = await api.user;

    final port = settings.port.isEmpty ? '' : ':${settings.port}';
    final url = '${settings.host}$port/bis_painel/api/unidades';
    final uri = Uri.parse(url);

    final response = await http
        .get(uri, headers: {'token': user.token})
        .timeout(api.timeout)
        .catchError((e) {
          throw e;
        });

    if (response.statusCode != 200) {
      throw Exception(
          'GET /unidades call failed (${response.statusCode}): ${response.body}');
    }

    return (jsonDecode(response.body) as List<dynamic>)
        .map((e) => GetCompanyUnitResponse.fromJson(e))
        .toList();
  }
}

class GetCompanyUnitResponse {
  final int id;
  final String socialName;
  final String fantasyName;
  final String document;
  GetCompanyUnitResponse({
    required this.id,
    required this.socialName,
    required this.fantasyName,
    required this.document,
  });

  factory GetCompanyUnitResponse.fromJson(Map<String, dynamic> json) {
    return GetCompanyUnitResponse(
      id: int.parse(json['id_unidade']),
      socialName: json['razao_social'].toString().trim(),
      fantasyName: json['nome_fantasia'].toString().trim(),
      document: json['cnpj'],
    );
  }
}
