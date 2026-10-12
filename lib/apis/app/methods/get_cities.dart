import 'dart:convert';
import 'package:bis/apis/app/app_api.dart';
import 'package:bis/apis/app/bis_http.dart';

class GetCities {
  static Future<List<GetCityResponse>> execute({required AppApi api, String? uf}) async {
    final url = '${api.host}${api.port}/bis_painel/api/municipios?uf=${uf ?? ''}';
    final uri = Uri.parse(url);

    final response = await BisHttp.get(uri, headers: {'token': api.token}).timeout(api.timeout).catchError((e) {
          throw e;
        });

    if (response.statusCode != 200) {
      throw Exception('GET /municipios call failed (${response.statusCode}): ${response.body}');
    }

    return (jsonDecode(response.body) as List<dynamic>).map((e) => GetCityResponse.fromJson(e)).toList();
  }
}

class GetCityResponse {
  final int id;
  final String name;
  final String uf;
  final String? idIbge;
  GetCityResponse({required this.id, required this.name, required this.uf, this.idIbge});

  factory GetCityResponse.fromJson(dynamic json) {
    return GetCityResponse(
      id: int.parse(json['id']),
      name: json['nome'].toString().trim(),
      uf: json['uf'],
      idIbge: json['id_ibge'] ?? '',
    );
  }
}
