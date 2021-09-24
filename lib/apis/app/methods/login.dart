import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bis/apis/app/app_api.dart';

class Login {
  static Future<LoginResponse> execute(
      AppApi api, String user, String password) async {
    final settings = await api.settings;

    final port = settings.port.isEmpty ? '' : ':${settings.port}';
    final url = '${settings.host}$port/bis_painel/api/login';
    final uri = Uri.parse(url);

    final data = {
      'id_rep': user,
      'senha': password,
    };

    final response = await http
        .post(uri, body: jsonEncode(data))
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
