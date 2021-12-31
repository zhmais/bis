import 'dart:convert';

import 'package:bis/apis/app/app_api.dart';
import 'package:http/http.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;

class GetAnalitics {
  static Future<GetAnaliticsResponse> execute(
    AppApi api,
    DateTime? initDate,
    DateTime? finalDate,
  ) async {
    final url = '${api.host}${api.port}/bis_painel/api/analises?id_rep=${api.representativeId}' + (initDate == null ? '' : '&dt_inicial=${DateFormat('dd-MM-yyyy').format(initDate)}') + (finalDate == null ? '' : '&dt_final=${DateFormat('dd-MM-yyyy').format(finalDate)}');

    final uri = Uri.parse(url);

    try {
      final response = await http.get(uri, headers: {'token': api.token}).timeout(api.timeout).catchError((e) {
            throw e;
          });

      return GetAnaliticsResponse.parse(response);
    } catch (e) {
      return GetAnaliticsResponse(statusCode: null, message: 'Erro ao consultar: $e', orders: []);
    }
  }
}

class GetAnaliticsResponse {
  final int? statusCode;
  final String? message;
  final List<AnaliticsResponse> orders;
  GetAnaliticsResponse({
    required this.statusCode,
    required this.message,
    required this.orders,
  });

  factory GetAnaliticsResponse.parse(Response response) {
    return GetAnaliticsResponse(statusCode: response.statusCode, message: response.statusCode == 200 ? null : response.body, orders: (jsonDecode(response.body) as List<dynamic>).map((e) => AnaliticsResponse.fromJson(e)).toList());
  }
}

class AnaliticsResponse {
  final double? total;
  final int? totalPositive;
  AnaliticsResponse({
    this.total,
    this.totalPositive,
  });

  factory AnaliticsResponse.fromJson(dynamic json) {
    return AnaliticsResponse(
      total: json['total_liquido'] == null ? null : double.parse(json['total_liquido']),
      totalPositive: json['qtd_positivados'] == null ? null : int.parse(json['qtd_positivados']),
    );
  }
}
