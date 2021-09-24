import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bis/apis/app/app_api.dart';

class Estates {
  static Future<List<GetEstateResponse>> execute({required AppApi api}) async {
    final settings = await api.settings;
    final user = await api.user;

    final port = settings.port.isEmpty ? '' : ':${settings.port}';
    final url = '${settings.host}$port/bis_painel/api/estados';
    final uri = Uri.parse(url);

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
