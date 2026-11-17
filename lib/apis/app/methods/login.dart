import 'dart:convert';
import 'package:bis/apis/app/app_api.dart';
import 'package:bis/apis/app/bis_http.dart';
import 'package:bis/shared/utils/user_facing_error.dart';

class Login {
  static Future<LoginResponse> execute(AppApi api, String user, String password) async {
    try {
      await BisHttp.ensureSettingsLoaded();

      final url = '${api.host}${api.port}/bis_painel/api/login';
      final uri = Uri.parse(url);

      final header = {
        'Content-Type': 'application/json',
      };

      final data = {
        'id_rep': user,
        'senha': password,
      };

      final response = await BisHttp.post(uri, headers: header, body: jsonEncode(data)).timeout(api.timeout);

      if (response.statusCode == 200) {
        return LoginResponse.fromJson(response.statusCode, jsonDecode(response.body));
      }

      try {
        final body = jsonDecode(response.body);
        if (body is Map) {
          final message = (body['message'] ?? body['mensagem'] ?? '').toString();
          final sanitized = UserFacingError.sanitize(message);
          if (sanitized != null) {
            return LoginResponse.fail(response.statusCode, sanitized);
          }
          if (body.containsKey('success')) {
            return LoginResponse.fromJson(response.statusCode, body);
          }
        }
      } catch (_) {}

      return LoginResponse.fail(
        response.statusCode,
        UserFacingError.fromHttp(
          statusCode: response.statusCode,
          body: response.body,
          fallback: UserFacingError.loginFailed,
        ),
      );
    } catch (e) {
      return LoginResponse(
        statusCode: 500,
        success: false,
        message: UserFacingError.message(e, fallback: UserFacingError.loginFailed),
      );
    }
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
  final List<dynamic>? discounts;
  final List<dynamic>? discountsGroups;
  LoginResponse({
    required this.statusCode,
    required this.success,
    this.representativeId,
    this.representativeName,
    this.token,
    this.message,
    this.parameters,
    this.representatives,
    this.discounts,
    this.discountsGroups,
  });

  factory LoginResponse.fromJson(int statusCode, dynamic json) {
    final rawReps = json['representantes'];
    var representatives = json['success'] == true && rawReps != null ? rawReps.map((e) => RepresentativesResponse.fromJson(e)).toList() : null;
    var discounts = json['success'] == true && json['descontos'] != null ? json['descontos'].map((e) => DiscountsResponse.fromJson(e)).toList() : null;
    var discountsGroups = json['success'] == true && json['grupos_descontos'] != null ? json['grupos_descontos'].map((e) => DiscountsGroupsResponse.fromJson(e)).toList() : null;

    return LoginResponse(
      statusCode: statusCode,
      success: json['success'] == true,
      representativeId: json['id_rep'] == null ? null : int.parse(json['id_rep'].toString()),
      representativeName: _readRepresentativeName(json),
      token: json['token'],
      message: json['mensagem'] ?? json['message'],
      parameters: json['parametros'] == null ? null : ParametersResponse.fromJson(json['parametros']),
      representatives: json['representantes'] == null ? null : representatives,
      discounts: json['descontos'] == null ? null : discounts,
      discountsGroups: json['grupos_descontos'] == null ? null : discountsGroups,
    );
  }

  factory LoginResponse.fail(int statusCode, String message) {
    return LoginResponse(statusCode: statusCode, success: false, message: message);
  }

  /// `nome_rep` na raiz, ou o item de `representantes` com o mesmo `id_rep`.
  static String? _readRepresentativeName(dynamic json) {
    if (json is! Map) return null;
    final direct = json['nome_rep']?.toString().trim();
    if (direct != null && direct.isNotEmpty) return direct;

    final id = json['id_rep']?.toString();
    final list = json['representantes'];
    if (id == null || id.isEmpty || list is! List) return null;
    for (final item in list) {
      if (item is! Map || item['id_rep']?.toString() != id) continue;
      final name = item['nome_rep']?.toString().trim();
      if (name != null && name.isNotEmpty) return name;
    }
    return null;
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
  final String? grupoDescRep;

  ParametersResponse({
    this.orderMinimunValue,
    this.rejectOutOfStockSale,
    this.orderShareOption,
    this.quantityDecimals,
    this.orderNoteRequired,
    this.paymentTermDiscountType,
    this.defaultPriceListCode,
    this.grupoDescRep,
  });

  factory ParametersResponse.fromJson(dynamic json) {
    return ParametersResponse(
      orderMinimunValue: json['vr_pedido_minimo'] == null ? null : double.tryParse(json['vr_pedido_minimo'].toString()),
      rejectOutOfStockSale: json['autoriza_item_sem_estoque'] == null ? false : json['autoriza_item_sem_estoque'] == 'N',
      orderShareOption: json['exp_rel_ped_tipo'] as String?,
      quantityDecimals: json['qtd_casas_decimais_ped'] == null ? 0 : int.parse(json['qtd_casas_decimais_ped'].toString()),
      orderNoteRequired: json['obrig_envio_obs_ped'] == null ? false : json['obrig_envio_obs_ped'] == 'S',
      paymentTermDiscountType: json['acatar_desc_cond_pagto'] ?? 'C',
      defaultPriceListCode: json['id_tabela_padrao'] == null ? 0 : int.tryParse(json['id_tabela_padrao'].toString()) ?? 0,
      grupoDescRep: json['grupo_desc_rep'],
    );
  }
}

class RepresentativesResponse {
  final int? idRep;
  final String? nameRep;

  RepresentativesResponse({this.idRep, this.nameRep});

  factory RepresentativesResponse.fromJson(dynamic json) {
    return RepresentativesResponse(
      idRep: json['id_rep'] == null ? null : int.parse(json['id_rep'].toString()),
      nameRep: json['nome_rep'] == null ? null : json['nome_rep'],
    );
  }
}

class DiscountsResponse {
  final double? minValue;
  final double? maxValue;
  final double? percDesc;

  DiscountsResponse({
    this.minValue,
    this.maxValue,
    this.percDesc,
  });

  factory DiscountsResponse.fromJson(dynamic json) {
    return DiscountsResponse(
      minValue: json['vr_minimo'] == null ? 0 : double.parse(json['vr_minimo'].toString()),
      maxValue: json['vr_maximo'] == null ? 0 : double.parse(json['vr_maximo'].toString()),
      percDesc: json['perc_desc'] == null ? 0 : double.parse(json['perc_desc'].toString()),
    );
  }
}

class DiscountsGroupsResponse {
  final int? idEmpresa;
  final String? grupoDescParc;
  final String? grupoDescProd;
  final String? grupoDescRep;
  final double? percDesc;

  DiscountsGroupsResponse({
    this.idEmpresa,
    this.grupoDescParc,
    this.grupoDescProd,
    this.grupoDescRep,
    this.percDesc,
  });

  factory DiscountsGroupsResponse.fromJson(dynamic json) {
    return DiscountsGroupsResponse(
      idEmpresa: json['id_empresa'] == null ? 0 : int.tryParse(json['id_empresa'].toString()),
      grupoDescParc: json['grupo_desc_parc'],
      grupoDescProd: json['grupo_desc_prod'],
      grupoDescRep: json['grupo_desc_rep'],
      percDesc: json['perc_desc'] == null ? 0 : double.parse(json['perc_desc'].toString()),
    );
  }
}
