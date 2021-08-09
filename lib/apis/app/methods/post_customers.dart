import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:bis/apis/app/app_api.dart';

class PostCustomers {
  static Future<int> execute(AppApi api, Map data) async {
    final headers = {'token': api.token};
    final uri = Uri.parse(
        '${api.environment['host']}/cliente'); // TODO change to /clientes

    final response = await http
        .post(uri, headers: headers, body: jsonEncode(data))
        .timeout(api.timeout)
        .catchError((e) {
      throw e;
    });

    if (response.statusCode != 200) {
      throw Exception(
          'PostCustomers call failed (${response.statusCode}): ${response.body}');
    }

    return int.parse(response.body);
  }
}
