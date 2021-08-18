import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/auth/auth_controller.dart';
import 'package:bis/shared/cache/cache_controller.dart';
import 'package:bis/shared/widgets/future_progress_dialog/future_progress_dialog_widget.dart';
import 'package:flutter/material.dart';

class HomeController {
  Future<void> menuItemSelected(BuildContext context, String item) async {
    switch (item) {
      case 'Limpar Banco de Dados':
        await wipeDatabase();
        break;
      case 'Sair':
        final authController = AuthController();
        await authController.deleteUser();
        Navigator.pushReplacementNamed(context, '/login');
        break;
    }
  }

  Future<bool> updateCache(BuildContext context) async {
    final cacheController = CacheController();
    if (await cacheController.shouldUpdateCache()) {
      await FutureProgressDialogWidget.show(
          context, cacheController.updateCache(),
          message: 'Por favor aguarde...\nIsso pode demorar um pouco.');
    }

    return true;
  }

  Future<void> wipeDatabase() async => await DBProvider.instance.wipeDatabase();
}
