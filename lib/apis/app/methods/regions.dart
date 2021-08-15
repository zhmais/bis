import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bis/apis/app/app_api.dart';

class Regions {
  static Future<List<RegionResponse>> execute(AppApi api) async {
    final user = await api.user;

    final uri = Uri.parse('${api.environment['host']}/regioes');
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
        .map((e) => RegionResponse.fromJson(e))
        .toList();
  }
}

class RegionResponse {
  final int id;
  final String name;
  RegionResponse({required this.id, required this.name});

  factory RegionResponse.fromJson(dynamic json) {
    return RegionResponse(
      id: int.parse(json['id']),
      name: json['nome'].toString().trim(),
    );
  }
}
