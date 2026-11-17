import 'dart:convert';

import 'package:bis/apis/app/app_api.dart';
import 'package:http/http.dart';
import 'package:bis/apis/app/bis_http.dart';
import 'package:bis/shared/utils/user_facing_error.dart';
import 'package:intl/intl.dart';

class GetGoals {
  static Future<GetGoalslResponse> execute(AppApi api, DateTime? initDate, DateTime? finalDate, int? representativeId) async {
    if (representativeId == null || representativeId == 0) {
      return GetGoalslResponse(statusCode: 400, message: 'Código do representante não encontrado!', orders: []);
    }
    final url = '${api.host}${api.port}/bis_painel/api/metas?id_rep=$representativeId' + (initDate == null ? '' : '&dt_inicial=${DateFormat('dd-MM-yyyy').format(initDate)}') + (finalDate == null ? '' : '&dt_final=${DateFormat('dd-MM-yyyy').format(finalDate)}');

    final uri = Uri.parse(url);

    try {
      final response = await BisHttp.get(uri, headers: {'token': api.token}).timeout(api.timeout).catchError((e) {
            throw e;
          });

      return GetGoalslResponse.parse(response);
    } catch (e) {
      return GetGoalslResponse(
        statusCode: null,
        message: UserFacingError.message(e, fallback: UserFacingError.connection),
        orders: [],
      );
    }
  }
}

class GetGoalslResponse {
  final int? statusCode;
  final String? message;
  final List<GoalsResponse> orders;

  GetGoalslResponse({required this.statusCode, required this.message, required this.orders});

  factory GetGoalslResponse.parse(Response response) {
    if (response.statusCode != 200) {
      return GetGoalslResponse(
        statusCode: response.statusCode,
        message: UserFacingError.fromHttp(
          statusCode: response.statusCode,
          body: response.body,
          fallback: UserFacingError.requestFailed,
        ),
        orders: [],
      );
    }
    try {
      final decoded = jsonDecode(response.body);
      final rawList = decoded is List ? decoded : const [];
      final orders = <GoalsResponse>[];
      for (final item in rawList) {
        try {
          orders.add(GoalsResponse.fromJson(item));
        } catch (_) {}
      }
      return GetGoalslResponse(statusCode: 200, message: null, orders: orders);
    } catch (e) {
      return GetGoalslResponse(
        statusCode: response.statusCode,
        message: UserFacingError.invalidResponse,
        orders: [],
      );
    }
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
    final map = json is Map<String, dynamic> ? json : Map<String, dynamic>.from(json as Map);
    return GoalsResponse(
      date: _asDate(map['data']),
      representativeId: _asInt(map['id_rep']),
      representativeName: map['nome_rep']?.toString(),
      quantForeseen: _asInt(map['quant_previsto']),
      quantAccomplished: _asInt(map['quant_real']),
      valueForeseen: _asDouble(map['vr_previsto']),
      valueAccomplished: _asDouble(map['vr_real']),
      percent: _asDouble(map['perc']),
    );
  }
}

int? _asInt(dynamic value) {
  if (value == null || value == '') return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString().trim());
}

double? _asDouble(dynamic value) {
  if (value == null || value == '') return null;
  if (value is double) return value;
  if (value is num) return value.toDouble();
  var text = value.toString().trim();
  if (text.contains(',') && text.contains('.')) {
    text = text.replaceAll('.', '').replaceAll(',', '.');
  } else if (text.contains(',')) {
    text = text.replaceAll(',', '.');
  }
  return double.tryParse(text);
}

DateTime? _asDate(dynamic value) {
  if (value == null || value == '') return null;
  if (value is DateTime) return value;
  final text = value.toString().trim();
  final iso = DateTime.tryParse(text);
  if (iso != null) return iso;
  for (final pattern in ['dd-MM-yyyy', 'dd/MM/yyyy', 'yyyy-MM-dd', 'dd-MM-yyyy HH:mm:ss']) {
    try {
      return DateFormat(pattern).parse(text);
    } catch (_) {}
  }
  return null;
}
