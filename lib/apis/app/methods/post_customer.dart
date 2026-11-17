import 'dart:convert';
import 'package:bis/apis/app/app_api.dart';
import 'package:bis/apis/app/bis_http.dart';
import 'package:bis/shared/utils/user_facing_error.dart';

class PostCustomer {
  static Future<PostCustomerResponse> execute(AppApi api, Map data) async {
    final url = '${api.host}${api.port}/bis_painel/api/cliente';
    final uri = Uri.parse(url);

    final headers = {
      'Content-Type': 'application/json',
      'token': api.token,
    };

    try {
      final response = await BisHttp
          .post(uri, headers: headers, body: jsonEncode(data))
          .timeout(api.timeout);

      if (![200, 400].contains(response.statusCode)) {
        return PostCustomerResponse(
          statusCode: response.statusCode,
          status: false,
          message: UserFacingError.fromHttp(
            statusCode: response.statusCode,
            body: response.body,
            fallback: UserFacingError.customerSaveFailed,
          ),
        );
      }

      return PostCustomerResponse.parse(
          response.statusCode, jsonDecode(response.body));
    } catch (e) {
      return PostCustomerResponse(
        statusCode: 0,
        status: false,
        message: UserFacingError.message(
          e,
          fallback: UserFacingError.customerSaveFailed,
        ),
      );
    }
  }
}

class PostCustomerResponse {
  final int statusCode;
  final int? id;
  final bool status;
  final String? message;
  final String? details;
  PostCustomerResponse({
    required this.statusCode,
    this.id,
    this.status = false,
    this.message,
    this.details,
  });

  factory PostCustomerResponse.parse(int statusCode, dynamic body) {
    final success = body['status'] as bool? ?? false;
    return PostCustomerResponse(
      statusCode: statusCode,
      id: _parseId(body['id']),
      status: success,
      message: UserFacingError.sanitize(
        body['message']?.toString(),
        fallback: success ? null : UserFacingError.customerSaveFailed,
      ),
      details: UserFacingError.sanitize(body['details']?.toString()),
    );
  }

  static int? _parseId(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }
}
