import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bis/apis/app/app_api.dart';

class States {
  static Future<List<StateResponse>> execute(AppApi api) async {
    final headers = {'token': api.token};
    final uri = Uri.parse('${api.environment['host']}/estados');

    final response = await http
        .get(uri, headers: headers)
        .timeout(api.timeout)
        .catchError((e) {
      throw e;
    });

    if (response.statusCode != 200) {
      throw Exception(
          'States call failed (${response.statusCode}): ${response.body}');
    }

    return (jsonDecode(response.body) as List<dynamic>)
        .map((e) => StateResponse.fromJson(e))
        .toList();
  }
}

class StateResponse {
  final int uf;
  final String name;
  StateResponse({required this.uf, required this.name});

  factory StateResponse.fromJson(dynamic json) {
    return StateResponse(
      uf: int.parse(json['UF']),
      name: json['nome'],
    );
  }
}
