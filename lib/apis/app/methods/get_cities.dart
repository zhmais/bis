import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bis/apis/app/app_api.dart';

class GetCities {
  static Future<List<GetCityResponse>> execute(
      {required AppApi api, String? uf}) async {
    final user = await api.user;

    final uri =
        Uri.parse('${api.environment['host']}/municipios?uf=${uf ?? ''}');
    final response = await http
        .get(uri, headers: {'token': user.token})
        .timeout(api.timeout)
        .catchError((e) {
          throw e;
        });

    if (response.statusCode != 200) {
      throw Exception(
          'GET /municipios call failed (${response.statusCode}): ${response.body}');
    }

    return (jsonDecode(response.body) as List<dynamic>)
        .map((e) => GetCityResponse.fromJson(e))
        .toList();
  }
}

class GetCityResponse {
  final int id;
  final String name;
  final String uf;
  GetCityResponse({required this.id, required this.name, required this.uf});

  factory GetCityResponse.fromJson(dynamic json) {
    return GetCityResponse(
      id: int.parse(json['id']),
      name: json['nome'].toString().trim(),
      uf: json['uf'],
    );
  }
}
