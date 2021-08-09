import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bis/apis/app/app_api.dart';

class Regions {
  static Future<List<RegionsResponse>> execute(AppApi api) async {
    final headers = {'token': api.token};
    final uri = Uri.parse('${api.environment['host']}/regioes');

    final response = await http
        .get(uri, headers: headers)
        .timeout(api.timeout)
        .catchError((e) {
      throw e;
    });

    if (response.statusCode != 200) {
      throw Exception(
          'Regions call failed (${response.statusCode}): ${response.body}');
    }

    return (jsonDecode(response.body) as List<dynamic>)
        .map((e) => RegionsResponse.fromJson(e))
        .toList();
  }
}

class RegionsResponse {
  final int id;
  final String name;
  RegionsResponse({required this.id, required this.name});

  factory RegionsResponse.fromJson(dynamic json) {
    return RegionsResponse(
      id: int.parse(json['id']),
      name: json['nome'],
    );
  }
}
