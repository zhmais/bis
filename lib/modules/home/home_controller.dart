import 'package:bis/database/repositories/app_settings_repository.dart';
import 'package:bis/shared/cache/cache_controller.dart';
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/widgets/future_progress_dialog/future_progress_dialog_widget.dart';
import 'package:flutter/material.dart';

class HomeController {
  Future<void> updateCache(BuildContext context) async {
    final cacheController = CacheController();
    if (await cacheController.shouldUpdateCache()) {
      await FutureProgressDialogWidget.show(
          context, cacheController.updateCache(),
          message: 'Por favor aguarde...\nIsso pode demorar um pouco.');
    }
  }

  Future<void> info(BuildContext context) async {
    print('open info page');
    Navigator.of(context).pushNamed('/info');
  }

  Future<void> logout(BuildContext context) async {
    await FutureProgressDialogWidget.show(context, finishUserSession());
    Navigator.pushReplacementNamed(context, '/login');
  }

  Future<void> finishUserSession() async {
    var settings = await AppSettingsRepository.instance.get();
    settings = settings!.copyWith(
      loggedIn: false,
      representativeId: null,
      representativeName: null,
      token: null,
    );
    await AppSettingsRepository.instance.update(settings);
    Settings.instance.replaceWithAppSettings(settings);

    final cacheController = CacheController();
    await cacheController.clearData();
  }
}
