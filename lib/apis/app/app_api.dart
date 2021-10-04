import 'package:bis/apis/app/methods/get_cities.dart';
import 'package:bis/apis/app/methods/get_company_units.dart';
import 'package:bis/apis/app/methods/get_customers.dart';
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
import 'package:bis/apis/app/methods/post_order.dart';
import 'package:bis/database/repositories/settings_repository.dart';
import 'package:bis/shared/models/settings.dart';
import 'package:bis/shared/models/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppApi {
  final timeout = Duration(seconds: 60);

  AppApi._();
  static final AppApi instance = AppApi._();

  Settings? _settings;

  // Login
  Future<LoginResponse> login(String user, String password) async =>
      await Login.execute(this, user, password);

  // Regiões
  Future<List<GetRegionResponse>> getRegions() async =>
      await Regions.execute(api: this);

  // Grupos
  Future<List<GetGroupResponse>> getGroups() async =>
      await Groups.execute(api: this);

  // Estados
  Future<List<GetEstateResponse>> getEstates() async =>
      await Estates.execute(api: this);

  // Municipios
  Future<List<GetCityResponse>> getCities({String? uf}) async =>
      await GetCities.execute(api: this, uf: uf);

  // Unidades
  Future<List<GetCompanyUnitResponse>> getCompanyUnits(
          {int? companyUnitId}) async =>
      await GetCompanyUnits.execute(api: this);

  // Famílias
  Future<List<GetProductFamilyResponse>> getProductFamilies(
          {int? companyUnit}) async =>
      await GetProductFamilies.execute(api: this, companyUnitId: companyUnit);

  // Marcas
  Future<List<GetProductBrandResponse>> getProductBrands(
          {int? companyUnitId}) async =>
      await GetProductBrands.execute(api: this, companyUnitId: companyUnitId);

  // Tabelas de preço
  Future<List<GetPriceListResponse>> getPriceLists(
          {int? companyUnitId, int? customerId}) async =>
      await GetPriceLists.execute(
          api: this, companyUnitId: companyUnitId, customerId: customerId);

  // Condições de pagamento
  Future<List<GetPaymentTermResponse>> getPaymentTerms(
          {int? companyUnitId, int? customerId}) async =>
      await GetPaymentTerms.execute(
          api: this, companyUnitId: companyUnitId, customerId: customerId);

  // Produtos
  Future<List<GetProductResponse>> getProducts(
          {int? companyUnitId, int? priceListId}) async =>
      await GetProducts.execute(
          api: this, companyUnitId: companyUnitId, priceListId: priceListId);

  // Clientes
  Future<List<GetCustomerResponse>> getCustomers() async =>
      await GetCustomers.execute(api: this);

  Future<PostCustomerResponse> postCustomer(Map data) async =>
      await PostCustomer.execute(this, data);

  // Pedidos
  Future<PostOrderResponse> postOrder(Map data) async =>
      await PostOrder.execute(this, data);

  Future<GetOrderResponse> getOrders({
    required int? companyUnitId,
    required int? customerId,
    required String? type,
    required DateTime? initDate,
    required DateTime? finalDate,
  }) async =>
      await GetOrders.execute(
        this,
        companyUnitId,
        customerId,
        type,
        initDate,
        finalDate,
      );

  Future<UserModel> get user async {
    final instance = await SharedPreferences.getInstance();
    final json = instance.get('user') as String;
    return UserModel.fromJson(json);
  }

  Future<Settings> get settings async {
    if (_settings == null) _settings = await SettingsRepository.instance.get();
    return _settings!;
  }

  void updateSettings(Settings settings) => _settings = settings;
}
