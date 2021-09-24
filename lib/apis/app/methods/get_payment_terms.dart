import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bis/apis/app/app_api.dart';

class GetPaymentTerms {
  static Future<List<GetPaymentTermResponse>> execute(
      {required AppApi api, int? companyUnitId, int? customerId}) async {
    final settings = await api.settings;
    final user = await api.user;

    final port = settings.port.isEmpty ? '' : ':${settings.port}';
    final url =
        '${settings.host}$port/bis_painel/api/condpagtos?id_rep=${user.representativeId}&unidade=${companyUnitId ?? ''}&id_cliente=${customerId ?? ''}';
    final uri = Uri.parse(url);

    final response = await http
        .get(uri, headers: {'token': user.token})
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
  final double discountPercentage;
  final int mediumTerm;
  GetPaymentTermResponse({
    required this.companyUnitId,
    required this.paymentTermId,
    required this.name,
    required this.discountPercentage,
    required this.mediumTerm,
  });

  factory GetPaymentTermResponse.fromJson(Map<String, dynamic> json) {
    return GetPaymentTermResponse(
      companyUnitId: int.parse(json['id_empresa']),
      paymentTermId: int.parse(json['id_cond_pagto']),
      name: json['nome_condicao_pagto'].toString().trim(),
      discountPercentage: double.parse(json['perc_desc']),
      mediumTerm:
          json['prazo_medio'] != null ? int.parse(json['prazo_medio']) : 0,
    );
  }
}
