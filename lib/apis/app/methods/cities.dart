import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bis/apis/app/app_api.dart';

class Cities {
  static Future<List<CityResponse>> execute(AppApi api, String uf) async {
    final user = await api.user;

    final uri = Uri.parse('${api.environment['host']}/municipios?uf=$uf');
    final response = await http
        .get(uri, headers: {'token': user.token})
        .timeout(api.timeout)
        .catchError((e) {
          throw e;
        });

    if (response.statusCode != 200) {
      throw Exception(
          'Regions call failed (${response.statusCode}): ${response.body}');
    }

    return (jsonDecode(response.body) as List<dynamic>)
        .map((e) => CityResponse.fromJson(e))
        .toList();
  }
}

class CityResponse {
  final int id;
  final String name;
  final String uf;
  CityResponse({required this.id, required this.name, required this.uf});

  factory CityResponse.fromJson(dynamic json) {
    return CityResponse(
      id: int.parse(json['id']),
      name: json['nome'].toString().trim(),
      uf: json['uf'],
    );
  }
}
