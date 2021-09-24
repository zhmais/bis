import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bis/apis/app/app_api.dart';

class Groups {
  static Future<List<GetGroupResponse>> execute({required AppApi api}) async {
    final settings = await api.settings;
    final user = await api.user;

    final port = settings.port.isEmpty ? '' : ':${settings.port}';
    final url = '${settings.host}$port/bis_painel/api/grupos';
    final uri = Uri.parse(url);

    final response = await http
        .get(uri, headers: {'token': user.token})
        .timeout(api.timeout)
        .catchError((e) {
          throw e;
        });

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
