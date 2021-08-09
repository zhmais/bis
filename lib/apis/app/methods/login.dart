import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bis/apis/app/app_api.dart';

class Login {
  static Future<LoginResponse> execute(
      AppApi api, String user, String password) async {
    final headers = {'rep': user, 'senha': password};
    final uri = Uri.parse('${api.environment['host']}/login');

    final response = await http
        .post(uri, headers: headers)
        .timeout(api.timeout)
        .catchError((e) {
      throw e;
    });

    if (response.statusCode != 200) {
      throw Exception(
          'Login call failed (${response.statusCode}): ${response.body}');
    }

    return LoginResponse.fromJson(jsonDecode(response.body));
  }
}

class LoginResponse {
  final bool success;
  final String? token;
  final String? message;
  LoginResponse({
    required this.success,
    this.token,
    this.message,
  });

  factory LoginResponse.fromJson(dynamic json) {
    return LoginResponse(
      success: json['success'],
      token: json['token'] ?? null,
      message: json['mensagem'] ?? null,
    );
  }
}
