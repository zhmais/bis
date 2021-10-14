import 'dart:convert';
import 'package:bis/apis/app/app_api.dart';
import 'package:http/http.dart' as http;

class GetPaymentTerms {
  static Future<List<GetPaymentTermResponse>> execute(
      {required AppApi api, int? companyUnitId, int? customerId}) async {
    final url =
        '${api.host}${api.port}/bis_painel/api/condpagtos?id_rep=${api.representativeId}&unidade=${companyUnitId ?? ''}&id_cliente=${customerId ?? ''}';
    final uri = Uri.parse(url);

    final response = await http
        .get(uri, headers: {'token': api.token})
        .timeout(api.timeout)
        .catchError((e) {
          throw e;
        });

    if (response.statusCode != 200) {
      throw Exception(
          'GET /condpagtos call failed (${response.statusCode}): ${response.body}');
    }

    return (jsonDecode(response.body) as List<dynamic>)
        .map((e) => GetPaymentTermResponse.fromJson(e))
        .toList();
  }
}

class GetPaymentTermResponse {
  final int companyUnitId;
  final int paymentTermId;
  final String name;
  final double? discountPercentage;
  final double? maximumDiscountPercentage;
  final int mediumTerm;

  GetPaymentTermResponse({
    required this.companyUnitId,
    required this.paymentTermId,
    required this.name,
    required this.discountPercentage,
    required this.maximumDiscountPercentage,
    required this.mediumTerm,
  });

  factory GetPaymentTermResponse.fromJson(Map<String, dynamic> json) {
    return GetPaymentTermResponse(
      companyUnitId: int.parse(json['id_empresa']),
      paymentTermId: int.parse(json['id_cond_pagto']),
      name: json['nome_condicao_pagto'].toString().trim(),
      discountPercentage:
          json['perc_desc'] == null ? null : double.tryParse(json['perc_desc']),
      maximumDiscountPercentage: json['perc_desc_max'] == null
          ? null
          : double.tryParse(json['perc_desc_max']),
      mediumTerm:
          json['prazo_medio'] != null ? int.parse(json['prazo_medio']) : 0,
    );
  }
}
