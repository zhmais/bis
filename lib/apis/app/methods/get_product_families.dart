import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bis/apis/app/app_api.dart';

class GetProductFamilies {
  static Future<List<GetProductFamilyResponse>> execute(
      {required AppApi api, int? companyUnitId}) async {
    final settings = await api.settings;
    final user = await api.user;

    final port = settings.port.isEmpty ? '' : ':${settings.port}';
    final url =
        '${settings.host}$port/bis_painel/api/familias?unidade=${companyUnitId ?? ''}';
    final uri = Uri.parse(url);

    final response = await http
        .get(uri, headers: {'token': user.token})
        .timeout(api.timeout)
        .catchError((e) {
          throw e;
        });

    if (response.statusCode != 200) {
      throw Exception(
          'GET /familias call failed (${response.statusCode}): ${response.body}');
    }

    return (jsonDecode(response.body) as List<dynamic>)
        .map((e) => GetProductFamilyResponse.fromJson(e))
        .toList();
  }
}

class GetProductFamilyResponse {
  final int companyUnitId;
  final int productFamilyId;
  final String name;
  GetProductFamilyResponse({
    required this.companyUnitId,
    required this.productFamilyId,
    required this.name,
  });

  factory GetProductFamilyResponse.fromJson(Map<String, dynamic> json) {
    return GetProductFamilyResponse(
      companyUnitId: int.parse(json['id_empresa']),
      productFamilyId: int.parse(json['id_familia']),
      name: json['nome_familia'].toString().trim(), // nome_familia
    );
  }
}
