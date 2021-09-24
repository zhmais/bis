import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:bis/apis/app/app_api.dart';

class PostCustomers {
  static Future<int> execute(AppApi api, Map data) async {
    final settings = await api.settings;
    final user = await api.user;

    final port = settings.port.isEmpty ? '' : ':${settings.port}';
    final url = '${settings.host}$port/bis_painel/api/clientes';
    final uri = Uri.parse(url);

    final response = await http
        .post(uri, headers: {'token': user.token}, body: jsonEncode(data))
        .timeout(api.timeout)
        .catchError((e) {
      throw e;
    });

    if (response.statusCode != 200) {
      throw Exception(
          'PostCustomers call failed (${response.statusCode}): ${response.body}');
    }

    final responseBody = jsonDecode(response.body);
    return responseBody['id'];
  }
}
