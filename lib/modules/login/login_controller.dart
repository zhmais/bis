import 'package:bis/apis/app/app_api.dart';
import 'package:bis/apis/app/methods/login.dart';
import 'package:bis/shared/auth/auth_controller.dart';
import 'package:bis/shared/models/user_model.dart';
import 'package:bis/shared/widgets/alert_dialog/alert_dialog_widget.dart';
import 'package:bis/shared/widgets/future_progress_dialog/future_progress_dialog_widget.dart';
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

    try {
      final response = await FutureProgressDialogWidget.show(
          context,
          AppApi.instance.login(
              userController.text, passwordController.text)) as LoginResponse;

      if (!response.success) {
        await AlertDialogWidget.show(
            context: context,
            title: 'Oops',
            message: 'Usuário e/ou senha inválidos',
            positiveActionLabel: 'Ok',
            positiveAction: () => Navigator.pop(context));
        return;
      }

      final user = UserModel(
          representativeId: userController.text, token: response.token!);
      final authController = AuthController();
      await authController.saveUser(user);

      Navigator.pushReplacementNamed(context, '/home');
    } catch (e) {
      AlertDialogWidget.show(
        context: context,
        title: 'Oops',
        message:
            'Não conseguimos realizar o seu login, por gentileza verifique a conexão e tente novamente.\n$e',
        positiveActionLabel: 'Ok',
        positiveAction: () => Navigator.pop(context),
      );
    }
  }
}
