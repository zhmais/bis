import 'package:bis/apis/app/app_api.dart';
import 'package:bis/apis/app/methods/login.dart';
import 'package:bis/apis/app/methods/recovery.dart';
import 'package:bis/database/repositories/discounts_groups_respository.dart';
import 'package:bis/database/repositories/discounts_respository.dart';
import 'package:bis/database/repositories/representatives_repository.dart';
import 'package:bis/database/repositories/app_settings_repository.dart';
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/utils/form_scroll.dart';
import 'package:bis/shared/utils/user_facing_error.dart';
import 'package:bis/shared/widgets/alert_dialog/alert_dialog_widget.dart';
import 'package:bis/shared/widgets/future_progress_dialog/future_progress_dialog_widget.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

class LoginController {
  final formKey = GlobalKey<FormState>();
  final userController = TextEditingController();
  final passwordController = TextEditingController();

  bool showingPassword = false;
  bool rememberMe = true;

  /// Quando o servidor rejeita usuário/senha (ou falha de conexão no login).
  bool credentialsInvalid = false;
  String credentialsErrorMessage = 'Usuário ou senha inválidos';

  String? validateUser(String? value) {
    if (value?.isEmpty ?? true) return 'Informe o usuário';
    // Mensagem curta no campo (a completa vai no diálogo) para não esticar o layout.
    if (credentialsInvalid) return 'Usuário ou senha inválidos';
    return null;
  }

  String? validatePassword(String? value) {
    if (value?.isEmpty ?? true) return 'Informe a senha';
    if (credentialsInvalid) return 'Usuário ou senha inválidos';
    return null;
  }

  /// Retorna true se limpou o estado de erro (útil para evitar setState à toa).
  bool clearCredentialsError() {
    if (!credentialsInvalid) return false;
    credentialsInvalid = false;
    credentialsErrorMessage = 'Usuário ou senha inválidos';
    formKey.currentState?.validate();
    return true;
  }

  void toggleShowingPassword() => showingPassword = !showingPassword;

  void toggleRememberMe(bool? value) => rememberMe = value ?? false;

  Future<void> login(
    BuildContext context, {
    Future<void> Function()? onFormError,
  }) async {
    credentialsInvalid = false;

    final valid = await validateFormAndReveal(formKey);
    if (!valid) {
      await onFormError?.call();
      return;
    }

    try {
      final result = await FutureProgressDialogWidget.show(
        context,
        AppApi.instance.login(userController.text, passwordController.text),
      );

      if (result is! LoginResponse) {
        await _failCredentials(
          context,
          UserFacingError.connection,
          onFormError: onFormError,
        );
        return;
      }

      if (!result.success) {
        await _failCredentials(
          context,
          UserFacingError.sanitize(
                result.message,
                fallback: 'Usuário ou senha inválidos',
              ) ??
              'Usuário ou senha inválidos',
          onFormError: onFormError,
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

      // Sessão atual fica autenticada em memória; só persiste auto-login se "manter conectado".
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

      final persisted = rememberMe ? settings : settings.copyWith(loggedIn: false);
      await AppSettingsRepository.instance.update(persisted);
      Settings.instance.replaceWithAppSettings(settings);

      Navigator.pushReplacementNamed(context, '/home');
    } catch (e) {
      await _failCredentials(
        context,
        UserFacingError.message(e, fallback: UserFacingError.loginFailed),
        onFormError: onFormError,
      );
    }
  }

  Future<void> _failCredentials(
    BuildContext context,
    String message, {
    Future<void> Function()? onFormError,
  }) async {
    credentialsInvalid = true;
    credentialsErrorMessage = message;
    formKey.currentState?.validate();
    await onFormError?.call();

    if (!context.mounted) return;
    await AlertDialogWidget.show(
      context: context,
      title: '❌Oops',
      message: message,
      positiveActionLabel: '✅ OK',
      positiveAction: () => Navigator.pop(context),
    );
  }

  Future<void> recoveryPassword(BuildContext context) async {
    if (userController.text.isEmpty) {
      await AlertDialogWidget.show(
        context: context,
        title: '❌Oops',
        message: 'Informe o usuário para recuperar a senha.',
        positiveActionLabel: '✅ OK',
        positiveAction: () => Navigator.pop(context),
      );
      return;
    } else {
      RecoveryResponse recovery = await AppApi.instance.recovery(userController.text);

      await AlertDialogWidget.show(
        context: context,
        title: recovery.success == true ? '🥳 Sucesso!' : '❌Oops',
        message: UserFacingError.sanitize(
              recovery.message,
              fallback: UserFacingError.recoveryFailed,
            ) ??
            UserFacingError.recoveryFailed,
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
