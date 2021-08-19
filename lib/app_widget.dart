import 'package:bis/modules/customer/customer_register_page.dart';
import 'package:bis/modules/customer/customers_page.dart';
import 'package:bis/modules/home/home_page.dart';
import 'package:bis/modules/login/login_page.dart';
import 'package:bis/modules/splash/splash_page.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppWidget extends StatelessWidget {
  AppWidget({Key? key}) : super(key: key) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitDown,
      DeviceOrientation.portraitUp,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TH+ BIS',
      theme: ThemeData(
        primarySwatch: AppMaterialColors.paoloVeroneseGreen,
        primaryColor: AppColors.paoloVeroneseGreen,
        // appBarTheme: AppBarTheme(
        //     backwardsCompatibility: false,
        //     systemOverlayStyle: SystemUiOverlayStyle.light),
      ),
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => SplashPage(),
        '/login': (context) => LoginPage(),
        '/home': (context) => HomePage(),
        '/customers': (context) => CustomersPage(),
        '/customer_register': (context) => CustomerRegisterPage(
            customer: ModalRoute.of(context)!.settings.arguments as Customer?)
      },
    );
  }
}
