import 'package:bis/apis/app/app_api.dart';
import 'package:bis/apis/app/methods/login.dart';
import 'package:bis/database/repositories/representatives_repository.dart';
import 'package:bis/database/repositories/app_settings_repository.dart';
import 'package:bis/shared/models/app_settings.dart';
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/widgets/alert_dialog/alert_dialog_widget.dart';
import 'package:bis/shared/widgets/future_progress_dialog/future_progress_dialog_widget.dart';
import 'package:flutter/material.dart';
import 'package:package_info/package_info.dart';

class LoginController {
  final formKey = GlobalKey<FormState>();
  final userController = TextEditingController();
  final passwordController = TextEditingController();

  bool showingPassword = false;

  String? validateUser(String? value) => value?.isEmpty ?? true ? 'Informe o usuário' : null;

  String? validatePassword(String? value) => value?.isEmpty ?? true ? 'Informe a senha' : null;

  void toggleShowingPassword() => showingPassword = !showingPassword;

  Future<void> login(BuildContext context) async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    try {
      final result = await FutureProgressDialogWidget.show(context, AppApi.instance.login(userController.text, passwordController.text)) as LoginResponse;

      if (!result.success) {
        await AlertDialogWidget.show(context: context, title: '❌Oops', message: result.message!, positiveActionLabel: '✅ OK', positiveAction: () => Navigator.pop(context));
        return;
      }

      var settings = await AppSettingsRepository.instance.get() as AppSettings;
      settings = settings.copyWith(
        representativeId: result.representativeId,
        representativeName: result.representativeName,
        token: result.token,
        orderMinimunValue: result.parameters?.orderMinimunValue,
        orderNoteRequired: result.parameters?.orderNoteRequired,
        orderShareOption: result.parameters?.orderShareOption,
        quantityDecimals: result.parameters?.quantityDecimals,
        rejectOutOfStockSale: result.parameters?.rejectOutOfStockSale,
        paymentTermDiscountType: result.parameters?.paymentTermDiscountType,
        defaultPriceListCode: result.parameters?.defaultPriceListCode,
        loggedIn: true,
      );

      //Limpa e adicione os representantes
      RepresentativesRepository.instance.delete();
      RepresentativesRepository.instance.insert(result.representatives);

      //Atualiza as configs
      await AppSettingsRepository.instance.update(settings);
      Settings.instance.replaceWithAppSettings(settings);

      Navigator.pushReplacementNamed(context, '/home');
    } catch (e) {
      AlertDialogWidget.show(
        context: context,
        title: '🚫 Oops',
        message: 'Não conseguimos realizar o seu login, por gentileza verifique a conexão e tente novamente.\n$e',
        positiveActionLabel: 'Ok',
        positiveAction: () => Navigator.pop(context),
      );
    }
  }

  Future<PackageInfo> loadPackageInfo() async => await PackageInfo.fromPlatform();
}
