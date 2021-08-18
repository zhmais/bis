import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bis/apis/app/app_api.dart';

class Estates {
  static Future<List<GetEstateResponse>> execute({required AppApi api}) async {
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
          'GET /estados call failed (${response.statusCode}): ${response.body}');
    }

    return (jsonDecode(response.body) as List<dynamic>)
        .map((e) => GetEstateResponse.fromJson(e))
        .toList();
  }
}

class GetEstateResponse {
  final String uf;
  final String name;
  GetEstateResponse({required this.uf, required this.name});

  factory GetEstateResponse.fromJson(dynamic json) {
    return GetEstateResponse(
      uf: json['UF'],
      name: json['nome'],
    );
  }
}
