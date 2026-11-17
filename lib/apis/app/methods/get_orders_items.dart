import 'dart:convert';

import 'package:bis/apis/app/app_api.dart';
import 'package:http/http.dart';
import 'package:bis/apis/app/bis_http.dart';
import 'package:bis/shared/utils/user_facing_error.dart';

class GetOrdersItems {
  static Future<GetOrderItemsResponse> execute(AppApi api, int companyUnitId, int numPedido) async {
    final url = '${api.host}${api.port}/bis_painel/api/pedidosItens?id_empresa=$companyUnitId&num_pedido=$numPedido';
    final uri = Uri.parse(url);

    try {
      final response = await BisHttp.get(uri, headers: {'token': api.token}).timeout(api.timeout).catchError((e) {
            throw e;
          });

      return GetOrderItemsResponse.parse(response);
    } catch (e) {
      return GetOrderItemsResponse(
        statusCode: null,
        message: UserFacingError.message(e, fallback: UserFacingError.connection),
        orders: [],
      );
    }
  }
}

class GetOrderItemsResponse {
  final int? statusCode;
  final String? message;
  final List<OrderItemsResponse> orders;
  GetOrderItemsResponse({
    required this.statusCode,
    required this.message,
    required this.orders,
  });

  factory GetOrderItemsResponse.parse(Response response) {
    if (response.statusCode != 200) {
      return GetOrderItemsResponse(
        statusCode: response.statusCode,
        message: UserFacingError.fromHttp(
          statusCode: response.statusCode,
          body: response.body,
          fallback: UserFacingError.requestFailed,
        ),
        orders: [],
      );
    }
    return GetOrderItemsResponse(
      statusCode: response.statusCode,
      message: null,
      orders: (jsonDecode(response.body) as List<dynamic>).map((e) => OrderItemsResponse.fromJson(e)).toList(),
    );
  }
}

class OrderItemsResponse {
  final int? companyUnitId;
  final int? orderId;
  final String? productId;
  final String? productName;
  final int? brandId;
  final String? brandName;
  final String? familyName;
  final double? quantityRequired;
  final double? quantityDelivery;
  final double? valueUnit;
  final double? valueTotal;
  OrderItemsResponse({
    this.companyUnitId,
    this.orderId,
    this.productId,
    this.productName,
    this.brandId,
    this.brandName,
    this.familyName,
    this.quantityRequired,
    this.quantityDelivery,
    this.valueUnit,
    this.valueTotal,
  });

  factory OrderItemsResponse.fromJson(dynamic json) {
    return OrderItemsResponse(
      companyUnitId: json['id_empresa'] == null ? null : int.parse(json['id_empresa']),
      orderId: json['num_pedido'] == null ? null : int.parse(json['num_pedido']),
      productId: json['id_produto'] == null ? null : json['id_produto'],
      productName: json['nome_produto'] == null ? null : json['nome_produto'],
      brandId: json['id_marca'] == null ? null : int.parse(json['id_marca']),
      brandName: json['desc_marca'] == null ? null : json['desc_marca'],
      familyName: json['nome_familia'] == null ? null : json['nome_familia'],
      quantityRequired: json['quant_pedida'] == null ? null : double.parse(json['quant_pedida']),
      quantityDelivery: json['quant_entregue'] == null ? null : double.parse(json['quant_entregue']),
      valueUnit: json['vr_unitario'] == null ? null : double.parse(json['vr_unitario']),
      valueTotal: json['vr_total'] == null ? null : double.parse(json['vr_total']),
    );
  }
}
