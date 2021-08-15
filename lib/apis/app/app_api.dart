import 'package:bis/apis/app/environment.dart';
import 'package:bis/apis/app/methods/cities.dart';
import 'package:bis/apis/app/methods/customers.dart';
import 'package:bis/apis/app/methods/groups.dart';
import 'package:bis/apis/app/methods/login.dart';
import 'package:bis/apis/app/methods/post_customers.dart';
import 'package:bis/apis/app/methods/regions.dart';
import 'package:bis/apis/app/methods/estates.dart';
import 'package:bis/shared/models/user_model.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppApi {
  final environment = kReleaseMode ? Environment.release : Environment.debug;
  final timeout = Duration(seconds: 60);
  // final token =
  //     'eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJpZF9yZXAiOiI4MjUifQ.sWLaAd3jzkPWgQVimv73ZenVWSXT_Ji34qWqOgc6evM';

  AppApi._();
  static final AppApi instance = AppApi._();

  Future<LoginResponse> login(String user, String password) async =>
      await Login.execute(this, user, password);

  Future<List<RegionResponse>> getRegions() async =>
      await Regions.execute(this);

  Future<List<GroupResponse>> getGroups() async => await Groups.execute(this);

  Future<List<EstateResponse>> getEstates() async =>
      await Estates.execute(this);

  Future<List<CityResponse>> getCities(String uf) async =>
      await Cities.execute(this, uf);

  Future<List<CustomerResponse>> getCustomers() async =>
      await GetCustomers.execute(this);

  Future<int> postCustomer(Map data) async =>
      await PostCustomers.execute(this, data);

  Future<UserModel> get user async {
    final instance = await SharedPreferences.getInstance();
    final json = instance.get('user') as String;
    return UserModel.fromJson(json);
  }
}
