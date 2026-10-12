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
import 'package:bis/apis/app/methods/get_products_stock.dart';
import 'package:bis/apis/app/methods/login.dart';
import 'package:bis/apis/app/methods/post_customer.dart';
import 'package:bis/apis/app/methods/get_regions.dart';
import 'package:bis/apis/app/methods/get_estates.dart';
import 'package:bis/apis/app/methods/post_image.dart';
import 'package:bis/apis/app/methods/post_order.dart';
import 'package:bis/apis/app/methods/recovery.dart';
import 'package:bis/shared/settings.dart';
import 'package:flutter/material.dart';

import 'methods/get_financials.dart';
import 'methods/get_orders_items.dart';

class AppApi {
  final timeout = Duration(seconds: 60);

  AppApi._();
  static final AppApi instance = AppApi._();

  /*
  |--------------------------------------------------------------------------
  | Login
  |--------------------------------------------------------------------------
  */
  Future<LoginResponse> login(String user, String password) async {
    return await Login.execute(this, user, password);
  }

  Future<RecoveryResponse> recovery(String user) async {
    return await Recovery.execute(this, user);
  }

  /*
  |--------------------------------------------------------------------------
  | Empresas
  |--------------------------------------------------------------------------
  */
  Future<List<GetCompanyUnitResponse>> getCompanyUnits() async {
    return await GetCompanyUnits.execute(api: this);
  }

  /*
  |--------------------------------------------------------------------------
  | Clientes
  |--------------------------------------------------------------------------
  */
  Future<List<GetCustomerResponse>> getCustomers() async {
    return await GetCustomers.execute(api: this);
  }

  Future<List<GetEstateResponse>> getEstates() async {
    return await Estates.execute(api: this);
  }

  Future<List<GetCityResponse>> getCities({String? uf}) async {
    return await GetCities.execute(api: this, uf: uf);
  }

  Future<List<GetGroupResponse>> getGroups() async {
    return await Groups.execute(api: this);
  }

  Future<List<GetRegionResponse>> getRegions() async {
    return await Regions.execute(api: this);
  }

  Future<List<GetPaymentTermResponse>> getPaymentTerms() async {
    return await GetPaymentTerms.execute(api: this);
  }

  Future<GetCustomerPaymentTermResponse> getCustomerPaymentTerms() async {
    return await GetCustomerPaymentTerm.execute(api: this);
  }

  /*
  |--------------------------------------------------------------------------
  | Produtos
  |--------------------------------------------------------------------------
  */
  Future<List<GetProductResponse>> getProducts() async {
    return await GetProducts.execute(api: this);
  }

  Future<List<GetProductStockResponse>> getProductsStock() async {
    return await GetProductStock.execute(api: this);
  }

  Future<List<GetProductBrandResponse>> getProductBrands() async {
    return await GetProductBrands.execute(api: this);
  }

  Future<List<GetProductFamilyResponse>> getProductFamilies() async {
    return await GetProductFamilies.execute(api: this);
  }

  Future<List<GetPriceListResponse>> getPriceLists() async {
    return await GetPriceLists.execute(api: this);
  }

  Future<GetCustomerPriceListResponse> getCustomerPriceList() async {
    return await GetCustomerPriceList.execute(api: this);
  }

  /*
  |--------------------------------------------------------------------------
  | Pedidos
  |--------------------------------------------------------------------------
  */
  Future<GetOrderResponse> getOrders({required int? companyUnitId, required int? customerId, required String? type, required int? representativeId, required DateTime? initDate, required DateTime? finalDate}) async {
    return await GetOrders.execute(this, companyUnitId, customerId, type, representativeId, initDate, finalDate);
  }

  Future<GetOrderItemsResponse> getOrdersItems({required int companyUnitId, required int numPedido}) async {
    return await GetOrdersItems.execute(this, companyUnitId, numPedido);
  }

  /*
  |--------------------------------------------------------------------------
  | Outros
  |--------------------------------------------------------------------------
  */
  Future<GetFinancialResponse> getFinancials({
    required int? companyUnitId,
    required int? customerId,
    required DateTime? initDate,
    required DateTime? finalDate,
    int? representativeId,
  }) async {
    return await GetFinancials.execute(
      this,
      companyUnitId,
      customerId,
      initDate,
      finalDate,
      representativeId: representativeId,
    );
  }

  Future<GetGoalslResponse> getGoals({required DateTime? initDate, required DateTime? finalDate, required int? representative}) async {
    return await GetGoals.execute(this, initDate, finalDate, representative);
  }

  Future<GetAnaliticsResponse> getAnalitics({required DateTime? initDate, required DateTime? finalDate, int? representative}) async {
    return await GetAnalitics.execute(this, initDate, finalDate, representative);
  }

  /*
  |--------------------------------------------------------------------------
  | Grava ERP
  |--------------------------------------------------------------------------
  */
  Future<PostCustomerResponse> postCustomer(Map data) async => await PostCustomer.execute(this, data);

  Future<PostOrderResponse> postOrder(Map data) async => await PostOrder.execute(this, data);

  Future<PostImageResponse> sendImage(BuildContext context, String idKey, String type, String fileName, String filePath) async {
    return await PostImage.execute(context, this, idKey, type, fileName, filePath);
  }

  int get representativeId => Settings.instance.representativeId!;
  String get token => Settings.instance.token;
  String get host => Settings.instance.host;
  String get port {
    final raw = Settings.instance.port.trim();
    if (raw.isEmpty) return '';
    // Aceita porta salva como "8082" ou ":8082" (legado) sem duplicar o ":".
    return raw.startsWith(':') ? raw : ':$raw';
  }
  String get grupoDescRep => Settings.instance.grupoDescRep;
}
