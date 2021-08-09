import 'package:bis/apis/app/environment.dart';
import 'package:bis/apis/app/methods/cities.dart';
import 'package:bis/apis/app/methods/customers.dart';
import 'package:bis/apis/app/methods/groups.dart';
import 'package:bis/apis/app/methods/login.dart';
import 'package:bis/apis/app/methods/post_customers.dart';
import 'package:bis/apis/app/methods/regions.dart';
import 'package:bis/apis/app/methods/states.dart';
import 'package:flutter/foundation.dart';

class AppApi {
  final environment = kReleaseMode ? Environment.release : Environment.debug;
  final timeout = Duration(seconds: 60);
  final token =
      'eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJpZF9yZXAiOiI4MjUifQ.sWLaAd3jzkPWgQVimv73ZenVWSXT_Ji34qWqOgc6evM';

  static final AppApi _singleton = AppApi._instance();
  factory AppApi() => _singleton;
  AppApi._instance();

  Future<LoginResponse> login(String user, String password) async =>
      await Login.execute(this, user, password);

  Future<List<RegionsResponse>> getRegions() async =>
      await Regions.execute(this);

  Future<List<GroupResponse>> getGroups() async => await Groups.execute(this);

  Future<List<StateResponse>> getStates() async => await States.execute(this);

  Future<List<CityResponse>> getCities(String uf) async =>
      await Cities.execute(this, uf);

  Future<List<CustomerResponse>> getCustomers(int representativeId) async =>
      await GetCustomers.execute(this, representativeId);

  Future<int> postCustomer(Map data) async =>
      await PostCustomers.execute(this, data);
}
