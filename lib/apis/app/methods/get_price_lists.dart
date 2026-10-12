import 'dart:convert';
import 'package:bis/apis/app/app_api.dart';
import 'package:bis/apis/app/bis_http.dart';

class GetPriceLists {
  static Future<List<GetPriceListResponse>> execute({required AppApi api}) async {
    final url = '${api.host}${api.port}/bis_painel/api/tabelas?id_rep=${AppApi.instance.representativeId}';
    final uri = Uri.parse(url);

    final response = await BisHttp.get(uri, headers: {'token': api.token}).timeout(api.timeout).catchError((e) {
          throw e;
        });

    if (response.statusCode != 200) {
      throw Exception('GET /tabelas units call failed (${response.statusCode}): ${response.body}');
    }

    return (jsonDecode(response.body) as List<dynamic>).map((e) => GetPriceListResponse.fromJson(e)).toList();
  }
}

class GetPriceListResponse {
  final int companyUnitId;
  final int priceListId;
  final int representativeId;
  final String name;
  final int? code;
  GetPriceListResponse({
    required this.companyUnitId,
    required this.priceListId,
    required this.representativeId,
    required this.name,
    this.code,
  });

  factory GetPriceListResponse.fromJson(Map<String, dynamic> json) {
    return GetPriceListResponse(
      companyUnitId: int.parse(json['id_empresa']),
      priceListId: int.parse(json['id_tabela_preco']),
      representativeId: int.parse(json['id_rep']),
      name: json['nome_tabela_preco'].toString().trim(),
      code: int.tryParse(json['codtab'] ?? ''),
    );
  }
}
