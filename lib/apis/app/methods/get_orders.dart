import 'dart:convert';

import 'package:bis/apis/app/app_api.dart';
import 'package:http/http.dart';
import 'package:bis/apis/app/bis_http.dart';
import 'package:bis/shared/utils/user_facing_error.dart';
import 'package:intl/intl.dart';

class GetOrders {
  static Future<GetOrderResponse> execute(
    AppApi api,
    int? companyUnitId,
    int? customerId,
    String? type,
    int? representativeId,
    DateTime? initDate,
    DateTime? finalDate,
  ) async {
    final url = '${api.host}${api.port}/bis_painel/api/pedidos?'
            'id_rep=$representativeId' +
        (companyUnitId == null ? '' : '&unidade=$companyUnitId') +
        (customerId == null ? '' : '&id_cliente=$customerId') +
        (type == null ? '' : '&tipo_movimento=$type') +
        (initDate == null ? '' : '&dt_inicial=${DateFormat('dd-MM-yyyy').format(initDate)}') +
        (finalDate == null ? '' : '&dt_final=${DateFormat('dd-MM-yyyy').format(finalDate)}');

    final uri = Uri.parse(url);

    try {
      final response = await BisHttp.get(uri, headers: {'token': api.token}).timeout(api.timeout).catchError((e) {
            throw e;
          });

      return GetOrderResponse.parse(response);
    } catch (e) {
      return GetOrderResponse(
        statusCode: null,
        message: UserFacingError.message(e, fallback: UserFacingError.connection),
        orders: [],
      );
    }
  }
}

class GetOrderResponse {
  final int? statusCode;
  final String? message;
  final List<OrderResponse> orders;
  GetOrderResponse({
    required this.statusCode,
    required this.message,
    required this.orders,
  });

  factory GetOrderResponse.parse(Response response) {
    if (response.statusCode != 200) {
      return GetOrderResponse(
        statusCode: response.statusCode,
        message: UserFacingError.fromHttp(
          statusCode: response.statusCode,
          body: response.body,
          fallback: UserFacingError.requestFailed,
        ),
        orders: [],
      );
    }
    return GetOrderResponse(
      statusCode: response.statusCode,
      message: null,
      orders: (jsonDecode(response.body) as List<dynamic>).map((e) => OrderResponse.fromJson(e)).toList(),
    );
  }
}

class OrderResponse {
  final int? companyUnitId;
  final String? companyUnitName;
  final String? companyUnitSocialName;
  final int? orderId;
  final int? customerId;
  final String? partnerName;
  final String? customerOrderNumber;
  final DateTime? issueDate;
  final double? grossValue;
  final double? discountValue;
  final double? value;
  final String? invoiceKey;
  final String? type;
  final String? typeName;
  final int? representativeId;
  final String? representativeName;
  OrderResponse({
    this.companyUnitId,
    this.companyUnitName,
    this.companyUnitSocialName,
    this.orderId,
    this.customerId,
    this.partnerName,
    this.customerOrderNumber,
    this.issueDate,
    this.grossValue,
    this.discountValue,
    this.value,
    this.invoiceKey,
    this.type,
    this.typeName,
    this.representativeId,
    this.representativeName,
  });

  factory OrderResponse.fromJson(dynamic json) {
    return OrderResponse(
      companyUnitId: json['id_empresa'] == null ? null : int.parse(json['id_empresa']),
      companyUnitName: json['razao_social_empresa'] == null ? null : json['razao_social_empresa'],
      companyUnitSocialName: json['nome_fantasia_empresa'] == null ? null : json['nome_fantasia_empresa'],
      orderId: json['num_pedido'] == null ? null : int.parse(json['num_pedido']),
      customerId: json['id_cliente'] == null ? null : int.parse(json['id_cliente']),
      partnerName: json['nome_cliente'] as String?,
      customerOrderNumber: json['num_pedido_cliente'] as String?,
      issueDate: json['dt_emissao'] != null ? DateTime.tryParse(json['dt_emissao']) : null,
      grossValue: json['total_bruto'] == null ? null : double.parse(json['total_bruto']),
      discountValue: json['total_desc'] == null ? null : double.parse(json['total_desc']),
      value: json['total_liquido'] == null ? null : double.parse(json['total_liquido']),
      invoiceKey: json['chave_nfe'] as String?,
      type: json['tipo_movimento'] as String?,
      typeName: json['nome_tipo_movimento'] as String?,
      representativeId: json['id_rep'] == null ? null : int.parse(json['id_rep']),
      representativeName: json['nome_rep'] as String?,
    );
  }
}
