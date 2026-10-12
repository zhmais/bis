import 'dart:convert';
import 'package:bis/apis/app/app_api.dart';
import 'package:bis/apis/app/bis_http.dart';

class GetProductFamilies {
  static Future<List<GetProductFamilyResponse>> execute({required AppApi api}) async {
    final url = '${api.host}${api.port}/bis_painel/api/familias?id_rep=${AppApi.instance.representativeId}';
    final uri = Uri.parse(url);

    final response = await BisHttp.get(uri, headers: {'token': api.token}).timeout(api.timeout).catchError((e) {
          throw e;
        });

    if (response.statusCode != 200) {
      throw Exception('GET /familias call failed (${response.statusCode}): ${response.body}');
    }

    return (jsonDecode(response.body) as List<dynamic>).map((e) => GetProductFamilyResponse.fromJson(e)).toList();
  }
}

class GetProductFamilyResponse {
  final int productFamilyId;
  final String name;
  GetProductFamilyResponse({
    required this.productFamilyId,
    required this.name,
  });

  factory GetProductFamilyResponse.fromJson(Map<String, dynamic> json) {
    return GetProductFamilyResponse(
      productFamilyId: int.parse(json['id_familia']),
      name: json['nome_familia'].toString().trim(), // nome_familia
    );
  }
}
