import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bis/apis/app/app_api.dart';

class GetProductBrands {
  static Future<List<GetProductBrandResponse>> execute(
      {required AppApi api, int? companyUnitId}) async {
    final settings = await api.settings;
    final user = await api.user;

    final port = settings.port.isEmpty ? '' : ':${settings.port}';
    final url =
        '${settings.host}$port/bis_painel/api/marcas?unidade=${companyUnitId ?? ''}';
    final uri = Uri.parse(url);

    final response = await http
        .get(uri, headers: {'token': user.token})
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
