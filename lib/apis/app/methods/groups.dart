import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bis/apis/app/app_api.dart';

class Groups {
  static Future<List<GroupResponse>> execute(AppApi api) async {
    final user = await api.user;

    final uri = Uri.parse('${api.environment['host']}/grupos');
    final response = await http
        .get(uri, headers: {'token': user.token})
        .timeout(api.timeout)
        .catchError((e) {
          throw e;
        });

    if (response.statusCode != 200) {
      throw Exception(
          'Groups call failed (${response.statusCode}): ${response.body}');
    }

    return (jsonDecode(response.body) as List<dynamic>)
        .map((e) => GroupResponse.fromJson(e))
        .toList();
  }
}

class GroupResponse {
  final int id;
  final String name;
  GroupResponse({required this.id, required this.name});

  factory GroupResponse.fromJson(dynamic json) {
    return GroupResponse(
      id: int.parse(json['id']),
      name: json['nome'].toString().trim(),
    );
  }
}
