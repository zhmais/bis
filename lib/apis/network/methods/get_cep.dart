import 'dart:convert';

import 'package:bis/apis/network/nework_api.dart';
import 'package:http/http.dart';
import 'package:http/http.dart' as http;

class GetCEP {
  static Future<GetCEPResponse> execute(NetworkApi api, String cep) async {
    final url = 'https://viacep.com.br/ws/$cep/json';

    final uri = Uri.parse(url);

    try {
      final response = await http.get(uri, headers: {}).timeout(api.timeout).catchError((e) {
            throw e;
          });

      return GetCEPResponse.parse(response);
    } catch (e) {
      return GetCEPResponse(statusCode: null, message: 'Erro ao consultar: $e', cep: null);
    }
  }
}

class GetCEPResponse {
  final int? statusCode;
  final String? message;
  final CepResponse? cep;
  GetCEPResponse({
    required this.statusCode,
    required this.message,
    required this.cep,
  });

  factory GetCEPResponse.parse(Response response) {
    CepResponse? address;

    if (response.statusCode == 200) {
      Map<String, dynamic> data = jsonDecode(response.body);
      address = CepResponse.fromJson(data);
    }

    return GetCEPResponse(
      statusCode: response.statusCode,
      message: response.statusCode == 200 ? null : response.body,
      cep: address,
    );
  }
}

class CepResponse {
  final String? logradouro;
  final String? bairro;
  final String? uf;
  final String? ibge;
  CepResponse({
    this.logradouro,
    this.bairro,
    this.uf,
    this.ibge,
  });

  factory CepResponse.fromJson(dynamic json) {
    return CepResponse(
      logradouro: json['logradouro'] == null ? null : json['logradouro'],
      bairro: json['bairro'] == null ? null : json['bairro'],
      uf: json['uf'] == null ? null : json['uf'],
      ibge: json['ibge'] == null ? null : json['ibge'],
    );
  }
}
