import 'package:bis/shared/auth/auth_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({Key? key}) : super(key: key);

  @override
  _SplashPageState createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    final authController = AuthController();
    SchedulerBinding.instance!.addPostFrameCallback((_) {
      authController.currentUser(context);
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setEnabledSystemUIOverlays([]);

    return Scaffold(
      backgroundColor: AppColors.caribbeanGreen,
      body: Center(
        child: Image.asset(
          AppImages.appIconSplash,
          fit: BoxFit.fitHeight,
        ),
      ),
    );
  }
}
