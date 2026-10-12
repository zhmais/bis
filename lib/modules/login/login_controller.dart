import 'package:bis/apis/app/app_api.dart';
import 'package:bis/apis/app/methods/login.dart';
import 'package:bis/apis/app/methods/recovery.dart';
import 'package:bis/database/repositories/discounts_groups_respository.dart';
import 'package:bis/database/repositories/discounts_respository.dart';
import 'package:bis/database/repositories/representatives_repository.dart';
import 'package:bis/database/repositories/app_settings_repository.dart';
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/widgets/alert_dialog/alert_dialog_widget.dart';
import 'package:bis/shared/widgets/future_progress_dialog/future_progress_dialog_widget.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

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
      final result = await FutureProgressDialogWidget.show(
        context,
        AppApi.instance.login(userController.text, passwordController.text),
      );

      if (result is! LoginResponse) {
        await AlertDialogWidget.show(
          context: context,
          title: '🚫 Oops',
          message: 'Não conseguimos realizar o seu login, por gentileza verifique a conexão e tente novamente.',
          positiveActionLabel: 'Ok',
          positiveAction: () => Navigator.pop(context),
        );
        return;
      }

      if (!result.success) {
        await AlertDialogWidget.show(
          context: context,
          title: '❌Oops',
          message: result.message ?? 'Usuário ou senha inválidos',
          positiveActionLabel: '✅ OK',
          positiveAction: () => Navigator.pop(context),
        );
        return;
      }

      final stored = await AppSettingsRepository.instance.get();
      if (stored == null) {
        await AlertDialogWidget.show(
          context: context,
          title: '🚫 Oops',
          message: 'Configure o host e a porta do servidor antes de entrar.',
          positiveActionLabel: 'Ok',
          positiveAction: () => Navigator.pop(context),
        );
        return;
      }

      var settings = stored.copyWith(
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
        grupoDescRep: result.parameters?.grupoDescRep,
      );

      await RepresentativesRepository.instance.delete();
      await RepresentativesRepository.instance.insert(result.representatives);

      await DiscountsRepository.instance.delete();
      await DiscountsRepository.instance.insert(result.discounts);

      await DiscountsGroupsRepository.instance.delete();
      await DiscountsGroupsRepository.instance.insert(result.discountsGroups);

      await AppSettingsRepository.instance.update(settings);
      Settings.instance.replaceWithAppSettings(settings);

      Navigator.pushReplacementNamed(context, '/home');
    } catch (e) {
      AlertDialogWidget.show(
        context: context,
        title: '🚫 Oops',
        message: 'Não conseguimos realizar o seu login, por gentileza verifique a conexão e tente novamente.',
        positiveActionLabel: 'Ok',
        positiveAction: () => Navigator.pop(context),
      );
    }
  }

  Future<void> recoveryPassword(BuildContext context) async {
    if (userController.text.isEmpty) {
      await AlertDialogWidget.show(
        context: context,
        title: '❌Oops',
        message: 'É necessário informar o usuário para recuperar sua senha!',
        positiveActionLabel: '✅ OK',
        positiveAction: () => Navigator.pop(context),
      );
      return;
    } else {
      RecoveryResponse recovery = await AppApi.instance.recovery(userController.text);

      await AlertDialogWidget.show(
        context: context,
        title: recovery.success == true ? '🥳 Sucesso!' : '❌Oops',
        message: recovery.message,
        positiveActionLabel: '✅ OK',
        positiveAction: () => Navigator.pop(context),
      );
    }
  }

  Future<PackageInfo> loadPackageInfo() async => await PackageInfo.fromPlatform();

  void showNetworkFailDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          elevation: 24.0,
          title: Text('🧐 Ops!'),
          content: Text(message),
          actions: [
            TextButton(
              child: Text('✅ OK'),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }
}
