import 'package:flutter/material.dart';

class LoginController {
  final formKey = GlobalKey<FormState>();
  final userController = TextEditingController();
  final passwordController = TextEditingController();

  bool showingPassword = false;

  String? validateUser(String? value) =>
      value?.isEmpty ?? true ? 'Informe o usuário' : null;

  String? validatePassword(String? value) =>
      value?.isEmpty ?? true ? 'Informe a senha' : null;

  void toggleShowingPassword() => showingPassword = !showingPassword;

  Future<void> login(BuildContext context) async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    Navigator.pushReplacementNamed(context, '/home');
  }
}
