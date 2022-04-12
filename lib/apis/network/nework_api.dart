import 'package:bis/apis/network/methods/get_cep.dart';
import 'package:bis/apis/network/methods/get_customer.dart';

class NetworkApi {
  final timeout = Duration(seconds: 10);

  NetworkApi._();
  static final NetworkApi instance = NetworkApi._();

  //GetCnpj
  Future<GetCustomerResponse> getCustomer(String cnpj) async => await GetCustomer.execute(this, cnpj);

  //GetCep
  Future<GetCEPResponse> getCEP(String cep) async => await GetCEP.execute(this, cep);
}
