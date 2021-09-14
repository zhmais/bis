import 'dart:io';

import 'package:bis/shared/auth/auth_controller.dart';
import 'package:bis/shared/cache/cache_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_images.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:delayed_display/delayed_display.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({Key? key}) : super(key: key);

  @override
  _SplashPageState createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  bool showProgress = false;
  @override
  void initState() {
    super.initState();

    final cacheController = CacheController();
    final authController = AuthController();
    SchedulerBinding.instance!.addPostFrameCallback((_) async {
      await cacheController.updateCache();
      await authController.currentUser(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    // SystemChrome.setEnabledSystemUIOverlays([]);

    return Scaffold(
      backgroundColor: AppColors.caribbeanGreen,
      body: Stack(
        children: [
          Center(
            child: Image.asset(
              AppImages.appIconSplash,
              fit: BoxFit.fitHeight,
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 42,
            child: DelayedDisplay(
              delay: Duration(seconds: 3),
              child: Platform.isIOS
                  ? SafeArea(child: CupertinoActivityIndicator(radius: 22))
                  : SafeArea(child: Center(child: CircularProgressIndicator())),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 90,
            child: DelayedDisplay(
              delay: Duration(seconds: 10),
              child: Text(
                'Por favor aguarde...\nIsso pode demorar um pouco',
                textAlign: TextAlign.center,
                style: TextStyles.buttonBackground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
