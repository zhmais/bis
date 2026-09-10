import 'package:bis/shared/utils/platform_info.dart';

import 'package:bis/shared/auth/auth_controller.dart';
import 'package:bis/shared/cache/cache_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_images.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:delayed_display/delayed_display.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';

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
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      try {
        await cacheController.updateCache(context);
        await authController.routerStartPage(context);
      } catch (e, stack) {
        debugPrint('Splash startup failed: $e\n$stack');
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/settings');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Image.asset(
                AppImages.appIconLight,
                height: 225,
                fit: BoxFit.fitHeight,
              ),
              Text(
                'BIS',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                  color: AppColors.caribbeanGreen,
                  fontSize: 48,
                  fontWeight: FontWeight.w300,
                  letterSpacing: 8,
                ),
              ),
              Text(
                'SISTEMAS',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                  color: AppColors.heading,
                  fontSize: 14,
                  fontWeight: FontWeight.w200,
                  letterSpacing: 3,
                ),
              ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 42,
            child: DelayedDisplay(
              delay: Duration(seconds: 3),
              child: isIOS ? SafeArea(child: CupertinoActivityIndicator(radius: 22)) : SafeArea(child: Center(child: CircularProgressIndicator())),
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
                style: TextStyles.buttonHeading,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
