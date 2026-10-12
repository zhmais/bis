import 'dart:convert';

import 'package:bis/apis/app/app_api.dart';
import 'package:http/http.dart' as http;
import 'package:bis/apis/app/bis_http.dart';

class GetCustomerPaymentTerm {
  static Future<GetCustomerPaymentTermResponse> execute({required AppApi api}) async {
    final url = '${api.host}${api.port}/bis_painel/api/condpagtosclientes?id_rep=${AppApi.instance.representativeId}';

    final uri = Uri.parse(url);
    final response = await BisHttp.get(uri, headers: {'token': api.token}).timeout(api.timeout);

    return GetCustomerPaymentTermResponse.parse(response);
  }
}

class GetCustomerPaymentTermResponse {
  final int statusCode;
  final String response;
  final List<CustomerPaymentTermItemResponse> items;

  GetCustomerPaymentTermResponse({
    required this.statusCode,
    required this.response,
    required this.items,
  });

  factory GetCustomerPaymentTermResponse.parse(http.Response response) {
    final json = response.statusCode == 200 ? jsonDecode(response.body) as List<dynamic> : [];
    return GetCustomerPaymentTermResponse(statusCode: response.statusCode, response: response.body, items: json.isEmpty ? [] : json.map((e) => CustomerPaymentTermItemResponse.parse(e)).toList());
  }
}

class CustomerPaymentTermItemResponse {
  final int representativeId;
  final int customerId;
  final int paymentTermId;

  CustomerPaymentTermItemResponse({
    required this.representativeId,
    required this.customerId,
    required this.paymentTermId,
  });

  factory CustomerPaymentTermItemResponse.parse(Map<String, dynamic> json) {
    return CustomerPaymentTermItemResponse(
      representativeId: int.parse(json['id_rep']),
      customerId: int.parse(json['id_cliente']),
      paymentTermId: int.parse(json['id_cond_pagto']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'representativeId': representativeId,
      'customerId': customerId,
      'paymentTermId': paymentTermId,
    };
  }
}
