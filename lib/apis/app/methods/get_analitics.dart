import 'dart:convert';

import 'package:bis/apis/app/app_api.dart';
import 'package:http/http.dart';
import 'package:bis/apis/app/bis_http.dart';
import 'package:bis/shared/utils/user_facing_error.dart';
import 'package:intl/intl.dart';

class GetAnalitics {
  static Future<GetAnaliticsResponse> execute(AppApi api, DateTime? initDate, DateTime? finalDate, int? representativeId) async {
    if (representativeId == null || representativeId == 0) {
      return GetAnaliticsResponse(statusCode: 400, message: 'Código do representante não encontrado!', orders: []);
    }
    final url = '${api.host}${api.port}/bis_painel/api/analises?id_rep=$representativeId' + (initDate == null ? '' : '&dt_inicial=${DateFormat('dd-MM-yyyy').format(initDate)}') + (finalDate == null ? '' : '&dt_final=${DateFormat('dd-MM-yyyy').format(finalDate)}');

    final uri = Uri.parse(url);

    try {
      final response = await BisHttp.get(uri, headers: {'token': api.token}).timeout(api.timeout).catchError((e) {
            throw e;
          });

      return GetAnaliticsResponse.parse(response);
    } catch (e) {
      return GetAnaliticsResponse(
        statusCode: null,
        message: UserFacingError.message(e, fallback: UserFacingError.connection),
        orders: [],
      );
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
    if (response.statusCode != 200) {
      return GetAnaliticsResponse(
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
      final orders = <AnaliticsResponse>[];
      for (final item in rawList) {
        try {
          orders.add(AnaliticsResponse.fromJson(item));
        } catch (_) {}
      }
      return GetAnaliticsResponse(statusCode: 200, message: null, orders: orders);
    } catch (e) {
      return GetAnaliticsResponse(
        statusCode: response.statusCode,
        message: UserFacingError.invalidResponse,
        orders: [],
      );
    }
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
    final map = json is Map<String, dynamic> ? json : Map<String, dynamic>.from(json as Map);
    return AnaliticsResponse(
      total: _asDouble(map['total_liquido']),
      totalPositive: _asInt(map['qtd_positivados']),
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
