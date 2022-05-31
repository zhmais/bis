import 'package:bis/apis/app/methods/get_analitics.dart';
import 'package:bis/apis/app/methods/get_cities.dart';
import 'package:bis/apis/app/methods/get_company_units.dart';
import 'package:bis/apis/app/methods/get_customer_payment_term.dart';
import 'package:bis/apis/app/methods/get_customer_price_list.dart';
import 'package:bis/apis/app/methods/get_customers.dart';
import 'package:bis/apis/app/methods/get_goals.dart';
import 'package:bis/apis/app/methods/get_orders.dart';
import 'package:bis/apis/app/methods/get_payment_terms.dart';
import 'package:bis/apis/app/methods/get_price_lists.dart';
import 'package:bis/apis/app/methods/get_product_brands.dart';
import 'package:bis/apis/app/methods/get_product_families.dart';
import 'package:bis/apis/app/methods/get_groups.dart';
import 'package:bis/apis/app/methods/get_products.dart';
import 'package:bis/apis/app/methods/login.dart';
import 'package:bis/apis/app/methods/post_customer.dart';
import 'package:bis/apis/app/methods/get_regions.dart';
import 'package:bis/apis/app/methods/get_estates.dart';
import 'package:bis/apis/app/methods/post_image.dart';
import 'package:bis/apis/app/methods/post_order.dart';
import 'package:bis/shared/settings.dart';
import 'package:flutter/material.dart';

import 'methods/get_financials.dart';
import 'methods/get_orders_items.dart';

class AppApi {
  final timeout = Duration(seconds: 60);

  AppApi._();
  static final AppApi instance = AppApi._();

  // Login
  Future<LoginResponse> login(String user, String password) async => await Login.execute(this, user, password);

  // Regiões
  Future<List<GetRegionResponse>> getRegions() async => await Regions.execute(api: this);

  // Grupos
  Future<List<GetGroupResponse>> getGroups() async => await Groups.execute(api: this);

  // Estados
  Future<List<GetEstateResponse>> getEstates() async => await Estates.execute(api: this);

  // Municipios
  Future<List<GetCityResponse>> getCities({String? uf}) async => await GetCities.execute(api: this, uf: uf);

  // Unidades
  Future<List<GetCompanyUnitResponse>> getCompanyUnits({int? companyUnitId}) async => await GetCompanyUnits.execute(api: this);

  // Famílias
  Future<List<GetProductFamilyResponse>> getProductFamilies({int? companyUnit}) async => await GetProductFamilies.execute(api: this, companyUnitId: companyUnit);

  // Marcas
  Future<List<GetProductBrandResponse>> getProductBrands({int? companyUnitId}) async => await GetProductBrands.execute(api: this, companyUnitId: companyUnitId);

  // Tabelas de preço
  Future<List<GetPriceListResponse>> getPriceLists({int? companyUnitId, int? customerId}) async => await GetPriceLists.execute(api: this, companyUnitId: companyUnitId, customerId: customerId);

  Future<GetCustomerPriceListResponse> getCustomerPriceList({int? companyUnitId}) async => await GetCustomerPriceList.execute(api: this, companyUnitId: companyUnitId);

  // Condições de pagamento
  Future<List<GetPaymentTermResponse>> getPaymentTerms({int? companyUnitId, int? customerId}) async => await GetPaymentTerms.execute(api: this, companyUnitId: companyUnitId, customerId: customerId);

  Future<GetCustomerPaymentTermResponse> getCustomerPaymentTerms({int? companyUnitId, int? customerId}) async => await GetCustomerPaymentTerm.execute(api: this, companyUnitId: companyUnitId);

  // Produtos
  Future<List<GetProductResponse>> getProducts({int? companyUnitId, int? priceListId}) async => await GetProducts.execute(api: this, companyUnitId: companyUnitId, priceListId: priceListId);

  // Clientes
  Future<List<GetCustomerResponse>> getCustomers() async => await GetCustomers.execute(api: this);

  Future<PostCustomerResponse> postCustomer(Map data) async => await PostCustomer.execute(this, data);

  // Pedidos
  Future<PostOrderResponse> postOrder(Map data) async => await PostOrder.execute(this, data);

  //Imagens
  Future<PostImageResponse> sendImage(BuildContext context, String idCustomer, String fileName, String filePath) async => await PostImage.execute(context, this, idCustomer, fileName, filePath);

  //Vendas
  Future<GetOrderResponse> getOrders({required int? companyUnitId, required int? customerId, required String? type, required int? representativeId, required DateTime? initDate, required DateTime? finalDate}) async {
    return await GetOrders.execute(this, companyUnitId, customerId, type, representativeId, initDate, finalDate);
  }

  //Vendas Itens
  Future<GetOrderItemsResponse> getOrdersItems({required int companyUnitId, required int numPedido}) async {
    return await GetOrdersItems.execute(this, companyUnitId, numPedido);
  }

  //Titulos
  Future<GetFinancialResponse> getFinancials({required int? companyUnitId, required int? customerId, required DateTime? initDate, required DateTime? finalDate}) async {
    return await GetFinancials.execute(this, companyUnitId, customerId, initDate, finalDate);
  }

  //Metas
  Future<GetGoalslResponse> getGoals({required DateTime? initDate, required DateTime? finalDate, required int? representative}) async {
    return await GetGoals.execute(this, initDate, finalDate, representative);
  }

  //Metas
  Future<GetAnaliticsResponse> getAnalitics({required DateTime? initDate, required DateTime? finalDate, int? representative}) async {
    return await GetAnalitics.execute(this, initDate, finalDate, representative);
  }

  int get representativeId => Settings.instance.representativeId!;
  String get token => Settings.instance.token;
  String get host => Settings.instance.host;
  String get port => Settings.instance.port.isEmpty ? '' : ':${Settings.instance.port}';
}
