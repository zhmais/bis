import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bis/apis/app/app_api.dart';

class GetPriceLists {
  static Future<List<GetPriceListResponse>> execute(
      {required AppApi api, int? companyUnitId, int? customerId}) async {
    final settings = await api.settings;
    final user = await api.user;

    final port = settings.port.isEmpty ? '' : ':${settings.port}';
    final url =
        '${settings.host}$port/bis_painel/api/tabelas?id_rep=${user.representativeId}&unidade=${companyUnitId ?? ''}&id_cliente=${customerId ?? ''}';
    final uri = Uri.parse(url);

    final response = await http
        .get(uri, headers: {'token': user.token})
        .timeout(api.timeout)
        .catchError((e) {
          throw e;
        });

    if (response.statusCode != 200) {
      throw Exception(
          'GET /tabelas units call failed (${response.statusCode}): ${response.body}');
    }

    return (jsonDecode(response.body) as List<dynamic>)
        .map((e) => GetPriceListResponse.fromJson(e))
        .toList();
  }
}

class GetPriceListResponse {
  final int companyUnitId;
  final int priceListId;
  final int representativeId;
  final String name;
  GetPriceListResponse({
    required this.companyUnitId,
    required this.priceListId,
    required this.representativeId,
    required this.name,
  });

  factory GetPriceListResponse.fromJson(Map<String, dynamic> json) {
    return GetPriceListResponse(
      companyUnitId: int.parse(json['id_empresa']),
      priceListId: int.parse(json['id_tabela_preco']),
      representativeId: int.parse(json['id_rep']),
      name: json['nome_tabela_preco'].toString().trim(),
    );
  }
}
