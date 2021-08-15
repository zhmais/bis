import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bis/apis/app/app_api.dart';

class Estates {
  static Future<List<EstateResponse>> execute(AppApi api) async {
    final user = await api.user;

    final uri = Uri.parse('${api.environment['host']}/estados');
    final response = await http
        .get(uri, headers: {'token': user.token})
        .timeout(api.timeout)
        .catchError((e) {
          throw e;
        });

    if (response.statusCode != 200) {
      throw Exception(
          'States call failed (${response.statusCode}): ${response.body}');
    }

    return (jsonDecode(response.body) as List<dynamic>)
        .map((e) => EstateResponse.fromJson(e))
        .toList();
  }
}

class EstateResponse {
  final String uf;
  final String name;
  EstateResponse({required this.uf, required this.name});

  factory EstateResponse.fromJson(dynamic json) {
    return EstateResponse(
      uf: json['UF'],
      name: json['nome'],
    );
  }
}
