import 'dart:convert';
import 'package:bis/apis/app/app_api.dart';
import 'package:http/http.dart' as http;

class Estates {
  static Future<List<GetEstateResponse>> execute({required AppApi api}) async {
    final url = '${api.host}${api.port}/bis_painel/api/estados';
    final uri = Uri.parse(url);

    final response = await http
        .get(uri, headers: {'token': api.token})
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
  final int? id;
  final String uf;
  final String name;
  GetEstateResponse({this.id, required this.uf, required this.name});

  factory GetEstateResponse.fromJson(dynamic json) {
    return GetEstateResponse(
      id: json['id'] != null ? int.tryParse(json['id']) : null,
      uf: json['uf'],
      name: json['nome'],
    );
  }
}
