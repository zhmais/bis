import 'dart:convert';

import 'package:bis/apis/app/app_api.dart';
import 'package:http/http.dart' as http;

class GetCustomerPriceList {
  static Future<GetCustomerPriceListResponse> execute(
      {required AppApi api, int? companyUnitId}) async {
    final url =
        '${api.host}${api.port}/bis_painel/api/tabelasclientes?id_rep=${api.representativeId}&unidade=${companyUnitId ?? ''}';
    final uri = Uri.parse(url);

    final response = await http
        .get(uri, headers: {'token': api.token})
        .timeout(api.timeout)
        .catchError((e) {
          throw e;
        });

    return GetCustomerPriceListResponse.parse(response);
  }
}

class GetCustomerPriceListResponse {
  final int statusCode;
  final String response;
  final List<PriceListResponseItem> items;

  GetCustomerPriceListResponse({
    required this.statusCode,
    required this.response,
    required this.items,
  });

  factory GetCustomerPriceListResponse.parse(http.Response response) {
    final json = jsonDecode(response.body) as List<dynamic>;
    return GetCustomerPriceListResponse(
        statusCode: response.statusCode,
        response: response.body,
        items: json.isEmpty
            ? []
            : json.map((e) => PriceListResponseItem.parse(e)).toList());
  }
}

class PriceListResponseItem {
  final int? companyUnitId;
  final int? representativeId;
  final int? customerId;
  final int? priceListId;

  PriceListResponseItem({
    this.companyUnitId,
    this.representativeId,
    this.customerId,
    this.priceListId,
  });

  factory PriceListResponseItem.parse(Map<String, dynamic> json) {
    return PriceListResponseItem(
      companyUnitId: int.parse(json['id_empresa']),
      representativeId: int.parse(json['id_rep']),
      customerId: int.parse(json['id_cliente']),
      priceListId: int.parse(json['id_tabela']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'companyUnitId': companyUnitId,
      'representativeId': representativeId,
      'customerId': customerId,
      'priceListId': priceListId,
    };
  }
}
