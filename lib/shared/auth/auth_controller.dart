import 'package:bis/database/repositories/app_settings_repository.dart';
import 'package:bis/shared/settings.dart';
import 'package:flutter/material.dart';

class AuthController {
  Future<void> routerStartPage(BuildContext context) async {
    final settings = await AppSettingsRepository.instance.get();

    if (settings == null) {
      Navigator.pushReplacementNamed(context, '/settings');
      return;
    }

    if (settings.loggedIn ?? false) {
      Settings.instance.init(settings);
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }
}
