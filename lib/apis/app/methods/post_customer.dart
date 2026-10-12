import 'dart:convert';
import 'package:bis/apis/app/app_api.dart';
import 'package:http/http.dart' as http;
import 'package:bis/apis/app/bis_http.dart';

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
          message: 'A requisição falhou',
          details: _extractErrorDetails(response),
        );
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

  static String _extractErrorDetails(http.Response response) {
    final body = response.body.trim();
    if (body.isEmpty) {
      return 'HTTP ${response.statusCode}';
    }

    try {
      final decoded = jsonDecode(body);
      if (decoded is Map) {
        final details = decoded['details'] ?? decoded['message'] ?? decoded['mensagem'];
        if (details != null && details.toString().isNotEmpty) {
          return '${details.toString()} (HTTP ${response.statusCode})';
        }
      }
    } catch (_) {
      // body is not JSON
    }

    final preview = body.length > 200 ? '${body.substring(0, 200)}...' : body;
    return 'HTTP ${response.statusCode}: $preview';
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
      id: _parseId(body['id']),
      status: body['status'] as bool? ?? false,
      message: body['message'] as String?,
      details: body['details'] as String?,
    );
  }

  static int? _parseId(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }
}
