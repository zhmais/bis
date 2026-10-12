import 'dart:convert';
import 'package:bis/apis/app/bis_http.dart';
import 'package:bis/apis/app/app_api.dart';

class Regions {
  static Future<List<GetRegionResponse>> execute({required AppApi api}) async {
    final url = '${api.host}${api.port}/bis_painel/api/regioes';
    final uri = Uri.parse(url);

    final response = await BisHttp.get(uri, headers: {'token': api.token}).timeout(api.timeout).catchError((e) {
          throw e;
        });

    if (response.statusCode != 200) {
      throw Exception('GET /regioes call failed (${response.statusCode}): ${response.body}');
    }

    return (jsonDecode(response.body) as List<dynamic>).map((e) => GetRegionResponse.fromJson(e)).toList();
  }
}

class GetRegionResponse {
  final int regionId;
  final String name;
  GetRegionResponse({required this.regionId, required this.name});

  factory GetRegionResponse.fromJson(dynamic json) {
    return GetRegionResponse(
      regionId: int.parse(json['id']),
      name: json['nome'].toString().trim(),
    );
  }
}
