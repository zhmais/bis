import 'dart:convert';

import 'package:bis/apis/app/app_api.dart';
import 'package:bis/apis/app/bis_http.dart';
import 'package:bis/shared/utils/user_facing_error.dart';

class PostOrder {
  static Future<PostOrderResponse> execute(AppApi api, Map data) async {
    final url = '${api.host}${api.port}/bis_painel/api/pedidos';
    final uri = Uri.parse(url);

    try {
      final response = await BisHttp
          .post(uri, headers: {'token': api.token}, body: jsonEncode(data))
          .timeout(api.timeout);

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
    return PostOrderResponse(
      statusCode: statusCode,
      id: body['id'] as int?,
      status: body['status'] as bool? ?? false,
      message: UserFacingError.sanitize(
        body['message']?.toString(),
        fallback: body['status'] == true ? null : UserFacingError.orderSendFailed,
      ),
      details: UserFacingError.sanitize(body['details']?.toString()),
    );
  }
}
