import 'dart:convert';
import 'package:bis/apis/app/app_api.dart';
import 'package:bis/apis/app/bis_http.dart';

class GetProductStock {
  static Future<List<GetProductStockResponse>> execute({required AppApi api}) async {
    final url = '${api.host}${api.port}/bis_painel/api/estoque?id_rep=${AppApi.instance.representativeId}';
    final uri = Uri.parse(url);

    final response = await BisHttp.get(uri, headers: {'token': api.token}).timeout(api.timeout).catchError((e) {
          throw e;
        });

    if (response.statusCode != 200) {
      throw Exception('GET /produtos call failed (${response.statusCode}): ${response.body}');
    }

    return (jsonDecode(response.body) as List<dynamic>).map((e) => GetProductStockResponse.fromJson(e)).toList();
  }
}

class GetProductStockResponse {
  final int companyUnitId;
  final String depositId;
  final String productId;
  final String productBatch;
  final String batchDate;
  final double stock;

  GetProductStockResponse({
    required this.companyUnitId,
    required this.depositId,
    required this.productId,
    required this.productBatch,
    required this.batchDate,
    required this.stock,
  });

  factory GetProductStockResponse.fromJson(Map<String, dynamic> json) {
    return GetProductStockResponse(
      companyUnitId: int.parse(json['id_empresa']),
      depositId: json['id_deposito'] ?? '',
      productId: json['id_produto'] ?? '',
      productBatch: json['num_lote'] ?? '',
      batchDate: json['dt_vencto_lote'] ?? '',
      stock: double.parse(json['saldo'] ?? 0),
    );
  }
}
