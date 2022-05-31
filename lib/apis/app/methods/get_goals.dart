import 'dart:convert';

import 'package:bis/apis/app/app_api.dart';
import 'package:http/http.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;

class GetGoals {
  static Future<GetGoalslResponse> execute(AppApi api, DateTime? initDate, DateTime? finalDate, int? representativeId) async {
    final url = '${api.host}${api.port}/bis_painel/api/metas?id_rep=$representativeId' + (initDate == null ? '' : '&dt_inicial=${DateFormat('dd-MM-yyyy').format(initDate)}') + (finalDate == null ? '' : '&dt_final=${DateFormat('dd-MM-yyyy').format(finalDate)}');

    final uri = Uri.parse(url);

    try {
      final response = await http.get(uri, headers: {'token': api.token}).timeout(api.timeout).catchError((e) {
            throw e;
          });

      return GetGoalslResponse.parse(response);
    } catch (e) {
      return GetGoalslResponse(statusCode: null, message: 'Erro ao consultar: $e', orders: []);
    }
  }
}

class GetGoalslResponse {
  final int? statusCode;
  final String? message;
  final List<GoalsResponse> orders;

  GetGoalslResponse({required this.statusCode, required this.message, required this.orders});

  factory GetGoalslResponse.parse(Response response) {
    return GetGoalslResponse(statusCode: response.statusCode, message: response.statusCode == 200 ? null : response.body, orders: (jsonDecode(response.body) as List<dynamic>).map((e) => GoalsResponse.fromJson(e)).toList());
  }
}

class GoalsResponse {
  final DateTime? date;
  final int? representativeId;
  final String? representativeName;
  final int? quantForeseen;
  final int? quantAccomplished;
  final double? valueForeseen;
  final double? valueAccomplished;
  final double? percent;
  GoalsResponse({
    this.date,
    this.representativeId,
    this.representativeName,
    this.quantForeseen,
    this.quantAccomplished,
    this.valueForeseen,
    this.valueAccomplished,
    this.percent,
  });

  factory GoalsResponse.fromJson(dynamic json) {
    return GoalsResponse(
      date: json['data'] != null ? DateTime.tryParse(json['data']) : null,
      representativeId: json['id_rep'] == null ? null : int.parse(json['id_rep']),
      representativeName: json['nome_rep'] == null ? null : json['nome_rep'],
      quantForeseen: json['quant_previsto'] == null ? null : int.parse(json['quant_previsto']),
      quantAccomplished: json['quant_real'] == null ? null : int.parse(json['quant_real']),
      valueForeseen: json['vr_previsto'] == null ? null : double.parse(json['vr_previsto']),
      valueAccomplished: json['vr_real'] == null ? null : double.parse(json['vr_real']),
      percent: json['perc'] == null ? null : double.parse(json['perc']),
    );
  }
}
