import 'package:bis/database/repositories/app_settings_repository.dart';
import 'package:bis/shared/cache/cache_controller.dart';
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/startup/page_preloader.dart';
import 'package:flutter/material.dart';

class AuthController {
  Future<void> routerStartPage(BuildContext context) async {
    final settings = await AppSettingsRepository.instance.get();
    if (!context.mounted) return;

    if (settings == null) {
      Navigator.pushReplacementNamed(context, '/settings');
      return;
    }

    Settings.instance.init(settings);
    PagePreloader.warm(context);
    if (settings.loggedIn ?? false) {
      CacheController.instance.warmUp();
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }
}
