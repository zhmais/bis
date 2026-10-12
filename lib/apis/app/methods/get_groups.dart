import 'dart:convert';
import 'package:bis/apis/app/app_api.dart';
import 'package:bis/apis/app/bis_http.dart';

class Groups {
  static Future<List<GetGroupResponse>> execute({required AppApi api}) async {
    final url = '${api.host}${api.port}/bis_painel/api/grupos';
    final uri = Uri.parse(url);

    final response = await BisHttp
        .get(uri, headers: {'token': api.token})
        .timeout(api.timeout);

    if (response.statusCode != 200) {
      throw Exception(
          'GET /grupos call failed (${response.statusCode}): ${response.body}');
    }

    return (jsonDecode(response.body) as List<dynamic>)
        .map((e) => GetGroupResponse.fromJson(e))
        .toList();
  }
}

class GetGroupResponse {
  final int id;
  final String name;
  GetGroupResponse({required this.id, required this.name});

  factory GetGroupResponse.fromJson(dynamic json) {
    return GetGroupResponse(
      id: int.parse(json['id']),
      name: json['nome'].toString().trim(),
    );
  }
}
