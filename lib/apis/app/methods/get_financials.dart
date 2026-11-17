import 'dart:convert';

import 'package:bis/apis/app/app_api.dart';
import 'package:bis/shared/settings.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart';
import 'package:bis/apis/app/bis_http.dart';
import 'package:bis/shared/utils/user_facing_error.dart';
import 'package:intl/intl.dart';

class GetFinancials {
  static Future<GetFinancialResponse> execute(
    AppApi api,
    int? companyUnitId,
    int? customerId,
    DateTime? initDate,
    DateTime? finalDate, {
    int? representativeId,
  }) async {
    final params = <String, String>{};
    final idRep = representativeId ?? await Settings.instance.ensureRepresentativeId();
    if (idRep == null) {
      return GetFinancialResponse(statusCode: 400, message: 'Código do representante não encontrado!', orders: []);
    }
    params['id_rep'] = '$idRep';
    if (companyUnitId != null) {
      params['unidade'] = '$companyUnitId';
    }
    if (customerId != null) {
      params['id_cliente'] = '$customerId';
    }
    if (initDate != null) {
      params['dt_inicial'] = DateFormat('dd-MM-yyyy').format(initDate);
    }
    if (finalDate != null) {
      params['dt_final'] = DateFormat('dd-MM-yyyy').format(finalDate);
    }

    final uri = Uri.parse('${api.host}${api.port}/bis_painel/api/titulos').replace(queryParameters: params);
    debugPrint('GET titulos $uri');

    try {
      final response = await BisHttp.get(uri, headers: {'token': api.token}).timeout(api.timeout);
      debugPrint('GET titulos status=${response.statusCode} bytes=${response.bodyBytes.length}');
      return GetFinancialResponse.parse(response);
    } catch (e) {
      debugPrint('GET titulos erro: $e');
      return GetFinancialResponse(
        statusCode: null,
        message: UserFacingError.message(e, fallback: UserFacingError.financialLoadFailed),
        orders: [],
      );
    }
  }
}

class GetFinancialResponse {
  final int? statusCode;
  final String? message;
  final List<FinancialResponse> orders;

  GetFinancialResponse({required this.statusCode, required this.message, required this.orders});

  factory GetFinancialResponse.parse(Response response) {
    if (response.statusCode != 200) {
      return GetFinancialResponse(
        statusCode: response.statusCode,
        message: UserFacingError.fromHttp(
          statusCode: response.statusCode,
          body: response.body,
          fallback: UserFacingError.financialLoadFailed,
        ),
        orders: [],
      );
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is String) {
        return GetFinancialResponse(
          statusCode: response.statusCode,
          message: UserFacingError.sanitize(decoded, fallback: UserFacingError.financialLoadFailed),
          orders: [],
        );
      }
      final rawList = _extractList(decoded);
      final orders = <FinancialResponse>[];
      for (final item in rawList) {
        try {
          orders.add(FinancialResponse.fromJson(item));
        } catch (e) {
          debugPrint('Titulo ignorado na leitura do financeiro: $e');
        }
      }
      return GetFinancialResponse(statusCode: 200, message: null, orders: orders);
    } catch (e) {
      debugPrint('Erro ao ler titulos: $e');
      return GetFinancialResponse(
        statusCode: response.statusCode,
        message: UserFacingError.invalidResponse,
        orders: [],
      );
    }
  }
}

List<dynamic> _extractList(dynamic decoded) {
  if (decoded is List) return decoded;
  if (decoded is Map) {
    if (decoded.containsKey('id_cliente') || decoded.containsKey('vr_titulo') || decoded.containsKey('dt_vencto') || decoded.containsKey('saldo_devedor')) {
      return [decoded];
    }
    for (final key in const ['data', 'titulos', 'dados', 'items', 'item', 'result', 'results', 'records', 'conteudo', 'retorno']) {
      final value = decoded[key];
      if (value is List) return value;
      if (value is Map) return _extractList(value);
    }
    final nestedMaps = decoded.values.whereType<Map>().toList();
    if (nestedMaps.isNotEmpty) return nestedMaps;
  }
  return const [];
}

class FinancialResponse {
  final int? companyUnitId;
  final String? companyUnitName;
  final String? companyUnitSocialName;
  final int? customerId;
  final String? partnerName;
  final int? representativeId;
  final String? representativeName;
  final int? orderId;
  final DateTime? issueDate;
  final DateTime? dueDate;
  final DateTime? paymentDate;
  final int? delay;
  final int? bankOrder;
  final String? numBankOrder;
  final int? portion;
  final double? orderValue;
  final double? debtorValue;
  final String? digitableLine;
  final String? note;
  FinancialResponse({
    this.companyUnitId,
    this.companyUnitName,
    this.companyUnitSocialName,
    this.customerId,
    this.partnerName,
    this.representativeId,
    this.representativeName,
    this.orderId,
    this.issueDate,
    this.dueDate,
    this.paymentDate,
    this.delay,
    this.bankOrder,
    this.numBankOrder,
    this.portion,
    this.orderValue,
    this.debtorValue,
    this.digitableLine,
    this.note,
  });

  factory FinancialResponse.fromJson(dynamic json) {
    final map = json is Map<String, dynamic> ? json : Map<String, dynamic>.from(json as Map);
    return FinancialResponse(
      companyUnitId: _asInt(map['id_empresa']),
      companyUnitName: _asString(map['razao_social_empresa']),
      companyUnitSocialName: _asString(map['nome_fantasia_empresa']),
      customerId: _asInt(map['id_cliente']),
      partnerName: _asString(map['nome_cliente']),
      representativeId: _asInt(map['id_rep_titulo']),
      representativeName: _asString(map['nome_rep_ritulo'] ?? map['nome_rep_titulo']),
      orderId: _asInt(map['num_pedido']),
      issueDate: _asDate(map['dt_emissao']),
      dueDate: _asDate(map['dt_vencto']),
      paymentDate: _asDate(map['dt_pagto']),
      delay: _asInt(map['dias_atraso']),
      bankOrder: _asInt(map['cod_banco']),
      portion: _asInt(map['parcela']),
      numBankOrder: _asString(map['num_boleto']),
      orderValue: _asDouble(map['vr_titulo']),
      debtorValue: _asDouble(map['saldo_devedor']),
      digitableLine: _asString(map['linha_digitavel']),
      note: _asString(map['observacao']),
    );
  }
}

int? _asInt(dynamic value) {
  if (value == null || value == '') return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString().trim());
}

double? _asDouble(dynamic value) {
  if (value == null || value == '') return null;
  if (value is double) return value;
  if (value is num) return value.toDouble();
  var text = value.toString().trim();
  if (text.contains(',') && text.contains('.')) {
    text = text.replaceAll('.', '').replaceAll(',', '.');
  } else if (text.contains(',')) {
    text = text.replaceAll(',', '.');
  }
  return double.tryParse(text);
}

String? _asString(dynamic value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty || text.toLowerCase() == 'null' ? null : text;
}

DateTime? _asDate(dynamic value) {
  if (value == null || value == '') return null;
  if (value is DateTime) return value;
  final text = value.toString().trim();
  final iso = DateTime.tryParse(text);
  if (iso != null) return iso;
  for (final pattern in ['dd-MM-yyyy', 'dd/MM/yyyy', 'yyyy-MM-dd', 'dd-MM-yyyy HH:mm:ss', 'dd/MM/yyyy HH:mm:ss']) {
    try {
      return DateFormat(pattern).parse(text);
    } catch (_) {}
  }
  return null;
}

