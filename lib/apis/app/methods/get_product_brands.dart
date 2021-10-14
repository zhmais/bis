import 'dart:convert';
import 'package:bis/apis/app/app_api.dart';
import 'package:http/http.dart' as http;

class GetProductBrands {
  static Future<List<GetProductBrandResponse>> execute(
      {required AppApi api, int? companyUnitId}) async {
    final url =
        '${api.host}${api.port}/bis_painel/api/marcas?unidade=${companyUnitId ?? ''}';
    final uri = Uri.parse(url);

    final response = await http
        .get(uri, headers: {'token': api.token})
        .timeout(api.timeout)
        .catchError((e) {
          throw e;
        });

    if (response.statusCode != 200) {
      throw Exception(
          'GET /marcas call failed (${response.statusCode}): ${response.body}');
    }

    return (jsonDecode(response.body) as List<dynamic>)
        .map((e) => GetProductBrandResponse.fromJson(e))
        .toList();
  }
}

class GetProductBrandResponse {
  final int companyUnitId;
  final int productBrandId;
  final String name;
  GetProductBrandResponse({
    required this.companyUnitId,
    required this.productBrandId,
    required this.name,
  });

  factory GetProductBrandResponse.fromJson(Map<String, dynamic> json) {
    return GetProductBrandResponse(
        companyUnitId: int.parse(json['id_empresa']),
        productBrandId: int.parse(json['id_marca']),
        name: json['nome_marca'].toString().trim());
  }
}
