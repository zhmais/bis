import 'dart:convert';

import 'package:bis/apis/app/app_api.dart';
import 'package:http/http.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;

class GetFinancials {
  static Future<GetFinancialResponse> execute(AppApi api, int? companyUnitId, int? customerId, DateTime? initDate, DateTime? finalDate) async {
    final url = '${api.host}${api.port}/bis_painel/api/titulos?id_rep=${api.representativeId}' + (companyUnitId == null ? '' : '&unidade=$companyUnitId') + (customerId == null ? '' : '&id_cliente=$customerId') + (initDate == null ? '' : '&dt_inicial=${DateFormat('dd-MM-yyyy').format(initDate)}') + (finalDate == null ? '' : '&dt_final=${DateFormat('dd-MM-yyyy').format(finalDate)}');

    final uri = Uri.parse(url);

    try {
      final response = await http.get(uri, headers: {'token': api.token}).timeout(api.timeout).catchError((e) {
            throw e;
          });

      return GetFinancialResponse.parse(response);
    } catch (e) {
      return GetFinancialResponse(statusCode: null, message: 'Erro ao consultar: $e', orders: []);
    }
  }
}

class GetFinancialResponse {
  final int? statusCode;
  final String? message;
  final List<FinancialResponse> orders;

  GetFinancialResponse({required this.statusCode, required this.message, required this.orders});

  factory GetFinancialResponse.parse(Response response) {
    return GetFinancialResponse(statusCode: response.statusCode, message: response.statusCode == 200 ? null : response.body, orders: (jsonDecode(response.body) as List<dynamic>).map((e) => FinancialResponse.fromJson(e)).toList());
  }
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
    return FinancialResponse(
      companyUnitId: json['id_empresa'] == null ? null : int.parse(json['id_empresa']),
      companyUnitName: json['razao_social_empresa'] == null ? null : json['razao_social_empresa'],
      companyUnitSocialName: json['nome_fantasia_empresa'] == null ? null : json['nome_fantasia_empresa'],
      customerId: json['id_cliente'] == null ? null : int.parse(json['id_cliente']),
      partnerName: json['nome_cliente'] as String?,
      representativeId: json['id_rep_titulo'] == null ? null : int.parse(json['id_rep_titulo']),
      representativeName: json['nome_rep_ritulo'] as String?,
      orderId: json['num_pedido'] == null ? null : int.parse(json['num_pedido']),
      issueDate: json['dt_emissao'] != null ? DateTime.tryParse(json['dt_emissao']) : null,
      dueDate: json['dt_vencto'] != null ? DateTime.tryParse(json['dt_vencto']) : null,
      paymentDate: json['dt_pagto'] != null ? DateTime.tryParse(json['dt_pagto']) : null,
      delay: json['dias_atraso'] == null ? null : int.parse(json['dias_atraso']),
      bankOrder: json['cod_banco'] == null ? null : int.parse(json['cod_banco']),
      portion: json['parcela'] == null ? null : int.parse(json['parcela']),
      numBankOrder: json['num_boleto'] as String?,
      orderValue: json['vr_titulo'] == null ? null : double.parse(json['vr_titulo']),
      debtorValue: json['saldo_devedor'] == null ? null : double.parse(json['saldo_devedor']),
      digitableLine: json['linha_digitavel'] as String?,
      note: json['observacao'] as String?,
    );
  }
}
