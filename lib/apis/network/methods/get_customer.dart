import 'dart:convert';

import 'package:bis/apis/network/nework_api.dart';
import 'package:bis/shared/utils/user_facing_error.dart';
import 'package:http/http.dart';
import 'package:http/http.dart' as http;

class GetCustomer {
  static Future<GetCustomerResponse> execute(NetworkApi api, String cnpj) async {
    final url = 'http://receitaws.com.br/v1/cnpj/$cnpj';

    final uri = Uri.parse(url);

    try {
      final response = await http.get(uri, headers: {}).timeout(api.timeout).catchError((e) {
            throw e;
          });

      return GetCustomerResponse.parse(response);
    } catch (e) {
      return GetCustomerResponse(
        statusCode: null,
        message: UserFacingError.message(e, fallback: UserFacingError.cnpjFailed),
        customer: null,
      );
    }
  }
}

class GetCustomerResponse {
  final int? statusCode;
  final String? message;
  final CustomerResponse? customer;
  GetCustomerResponse({
    required this.statusCode,
    required this.message,
    required this.customer,
  });

  factory GetCustomerResponse.parse(Response response) {
    CustomerResponse? customer;

    if (response.statusCode == 200) {
      Map<String, dynamic> data = jsonDecode(response.body);
      customer = CustomerResponse.fromJson(data);
    }

    return GetCustomerResponse(
      statusCode: response.statusCode,
      message: response.statusCode == 200
          ? null
          : UserFacingError.fromHttp(
              statusCode: response.statusCode,
              body: response.body,
              fallback: UserFacingError.cnpjFailed,
            ),
      customer: customer,
    );
  }
}

class CustomerResponse {
  final String? nome;
  final String? fantasia;
  final String? telefone;
  final String? email;
  final String? cep;
  final String? logradouro;
  final String? numero;
  final String? bairro;
  final String? complemento;
  CustomerResponse({
    this.nome,
    this.fantasia,
    this.telefone,
    this.email,
    this.cep,
    this.logradouro,
    this.numero,
    this.bairro,
    this.complemento,
  });

  factory CustomerResponse.fromJson(dynamic json) {
    return CustomerResponse(
      nome: json['nome'] == null ? null : json['nome'],
      fantasia: json['fantasia'] == null ? null : json['fantasia'],
      telefone: json['telefone'] == null ? null : json['telefone'],
      email: json['email'] == null ? null : json['email'],
      cep: json['cep'] == null ? null : json['cep'],
      logradouro: json['logradouro'] == null ? null : json['logradouro'],
      numero: json['numero'] == null ? null : json['numero'],
      bairro: json['bairro'] == null ? null : json['bairro'],
      complemento: json['complemento'] == null ? null : json['complemento'],
    );
  }
}
