import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bis/apis/app/app_api.dart';

class PostCustomer {
  static Future<PostCustomerResponse> execute(AppApi api, Map data) async {
    final settings = await api.settings;
    final user = await api.user;

    final port = settings.port.isEmpty ? '' : ':${settings.port}';
    final url = '${settings.host}$port/bis_painel/api/cliente';
    final uri = Uri.parse(url);

    try {
      final response = await http
          .post(uri, headers: {'token': user.token}, body: jsonEncode(data))
          .timeout(api.timeout)
          .catchError((e) {
        throw e;
      });

      if (![200, 400].contains(response.statusCode)) {
        return PostCustomerResponse(
            statusCode: response.statusCode,
            status: false,
            message: 'A requisição falhou');
      }

      return PostCustomerResponse.parse(
          response.statusCode, jsonDecode(response.body));
    } catch (e) {
      return PostCustomerResponse(
          statusCode: 0,
          status: false,
          message: 'A requisição falhou',
          details: e.toString());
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
    return PostCustomerResponse(
      statusCode: statusCode,
      id: body['id'] as int?,
      status: body['status'] as bool? ?? false,
      message: body['message'] as String?,
      details: body['details'] as String?,
    );
  }
}
