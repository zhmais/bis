import 'package:bis/database/repositories/settings_repository.dart';
import 'package:bis/shared/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthController {
  UserModel? _user;

  UserModel get user => _user!;

  void setUser(BuildContext context, UserModel? user) {
    if (user == null) {
      Navigator.pushReplacementNamed(context, '/login');
    } else {
      saveUser(user);
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  Future<void> saveUser(UserModel user) async {
    final instance = await SharedPreferences.getInstance();
    await instance.setString('user', user.toJson());
  }

  Future<void> deleteUser() async {
    final instance = await SharedPreferences.getInstance();
    await instance.remove('user');
  }

  Future<void> currentUser(BuildContext context) async {
    final instance = await SharedPreferences.getInstance();
    await Future.delayed(Duration(milliseconds: 2500));

    final settings = await SettingsRepository.instance.get();
    if (settings == null) {
      Navigator.pushReplacementNamed(context, '/settings');
      return;
    }

    if (instance.containsKey('user')) {
      final json = instance.get('user') as String;
      setUser(context, UserModel.fromJson(json));
    } else {
      setUser(context, null);
    }
  }
}
