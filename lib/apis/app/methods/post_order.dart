import 'dart:convert';

import 'package:bis/apis/app/app_api.dart';
import 'package:bis/apis/app/bis_http.dart';
import 'package:bis/shared/utils/user_facing_error.dart';
import 'package:flutter/foundation.dart';

class PostOrder {
  static Future<PostOrderResponse> execute(AppApi api, Map data) async {
    final url = '${api.host}${api.port}/bis_painel/api/pedidos';
    final uri = Uri.parse(url);

    try {
      debugPrint(
        'POST pedidos tipo=${data['tipo_movimento']} cond=${data['id_cond_pagto']} '
        'itens=${(data['itens'] as List?)?.length ?? 0}',
      );
      final response = await BisHttp
          .post(uri, headers: {'token': api.token}, body: jsonEncode(data))
          .timeout(api.timeout);

      final bodyPreview = response.body.length > 400
          ? '${response.body.substring(0, 400)}…'
          : response.body;
      debugPrint('POST pedidos status=${response.statusCode} body=$bodyPreview');

      if (![200, 400].contains(response.statusCode)) {
        return PostOrderResponse(
          statusCode: response.statusCode,
          status: false,
          message: UserFacingError.fromHttp(
            statusCode: response.statusCode,
            body: response.body,
            fallback: UserFacingError.orderSendFailed,
          ),
        );
      }

      return PostOrderResponse.parse(
          response.statusCode, jsonDecode(response.body));
    } catch (e) {
      debugPrint('POST pedidos erro: $e');
      return PostOrderResponse(
        statusCode: 0,
        status: false,
        message: UserFacingError.message(
          e,
          fallback: UserFacingError.orderSendFailed,
        ),
      );
    }
  }
}

class PostOrderResponse {
  final int statusCode;
  final int? id;
  final bool status;
  final String? message;
  final String? details;
  PostOrderResponse({
    required this.statusCode,
    this.id,
    this.status = false,
    this.message,
    this.details,
  });

  factory PostOrderResponse.parse(int statusCode, dynamic body) {
    final success = _parseStatus(body is Map ? body['status'] : null);
    return PostOrderResponse(
      statusCode: statusCode,
      id: _parseId(body is Map ? body['id'] : null),
      status: success,
      message: UserFacingError.sanitize(
        body is Map ? body['message']?.toString() : null,
        fallback: success ? null : UserFacingError.orderSendFailed,
      ),
      details: UserFacingError.sanitize(
        body is Map ? body['details']?.toString() : null,
      ),
    );
  }

  static bool _parseStatus(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final v = value.trim().toLowerCase();
      return v == 'true' || v == '1' || v == 'ok' || v == 'success';
    }
    return false;
  }

  static int? _parseId(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }
}
