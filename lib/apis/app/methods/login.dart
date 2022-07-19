import 'dart:convert';
import 'package:bis/apis/app/app_api.dart';
import 'package:http/http.dart' as http;

class Login {
  static Future<LoginResponse> execute(AppApi api, String user, String password) async {
    final url = '${api.host}${api.port}/bis_painel/api/login';
    final uri = Uri.parse(url);

    final header = {
      'Content-Type': 'application/json',
    };

    final data = {
      'id_rep': user,
      'senha': password,
    };

    final response = await http.post(uri, headers: header, body: jsonEncode(data)).timeout(api.timeout).catchError((e) {
      throw e;
    });

    if (response.statusCode != 200) {
      return LoginResponse.fail(
          response.statusCode,
          'Não conseguimos realizar o seu login\n'
          'Se o erro persistir procure o suporte');
    }

    return LoginResponse.fromJson(response.statusCode, jsonDecode(response.body));
  }
}

class LoginResponse {
  final int statusCode;
  final bool success;
  final int? representativeId;
  final String? representativeName;
  final String? token;
  final String? message;
  final ParametersResponse? parameters;
  final List<dynamic>? representatives;
  LoginResponse({
    required this.statusCode,
    required this.success,
    this.representativeId,
    this.representativeName,
    this.token,
    this.message,
    this.parameters,
    this.representatives,
  });

  factory LoginResponse.fromJson(int statusCode, dynamic json) {
    var representatives = json['success'] == true ? json['representantes'].map((e) => RepresentativesResponse.fromJson(e)).toList() : null;

    return LoginResponse(
      statusCode: statusCode,
      success: json['success'],
      representativeId: json['id_rep'] == null ? null : int.parse(json['id_rep']),
      representativeName: json['nome_rep'],
      token: json['token'],
      message: json['mensagem'],
      parameters: json['parametros'] == null ? null : ParametersResponse.fromJson(json['parametros']),
      representatives: json['representantes'] == null ? null : representatives,
    );
  }

  factory LoginResponse.fail(int statusCode, String message) {
    return LoginResponse(statusCode: statusCode, success: false, message: message);
  }
}

class ParametersResponse {
  final double? orderMinimunValue;
  final bool? rejectOutOfStockSale;
  final String? orderShareOption;
  final int? quantityDecimals;
  final bool? orderNoteRequired;
  final String? paymentTermDiscountType;
  final int? defaultPriceListCode;

  ParametersResponse({
    this.orderMinimunValue,
    this.rejectOutOfStockSale,
    this.orderShareOption,
    this.quantityDecimals,
    this.orderNoteRequired,
    this.paymentTermDiscountType,
    this.defaultPriceListCode,
  });

  factory ParametersResponse.fromJson(dynamic json) {
    return ParametersResponse(
      orderMinimunValue: json['vr_pedido_minimo'] == null ? null : double.tryParse(json['vr_pedido_minimo']),
      rejectOutOfStockSale: json['autoriza_item_sem_estoque'] == null ? false : json['autoriza_item_sem_estoque'] == 'N',
      orderShareOption: json['exp_rel_ped_tipo'] as String?,
      quantityDecimals: json['qtd_casas_decimais_ped'] == null ? 0 : int.parse(json['qtd_casas_decimais_ped']),
      orderNoteRequired: json['obrig_envio_obs_ped'] == null ? false : json['obrig_envio_obs_ped'] == 'S',
      paymentTermDiscountType: json['acatar_desc_cond_pagto'] ?? 'C',
      defaultPriceListCode: json['id_tabela_padrao'] == null ? 0 : int.tryParse(json['id_tabela_padrao']) ?? 0,
    );
  }
}

class RepresentativesResponse {
  final int? idRep;
  final String? nameRep;

  RepresentativesResponse({this.idRep, this.nameRep});

  factory RepresentativesResponse.fromJson(dynamic json) {
    return RepresentativesResponse(
      idRep: json['id_rep'] == null ? null : int.parse(json['id_rep']),
      nameRep: json['nome_rep'] == null ? null : json['nome_rep'],
    );
  }
}
