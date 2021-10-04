import 'package:bis/modules/city_search/city_search_page.dart';
import 'package:bis/modules/company_unit_search/company_unit_search_page.dart';
import 'package:bis/modules/customer/customer_register_page.dart';
import 'package:bis/modules/customer/customers_page.dart';
import 'package:bis/modules/customer_search/customer_search_page2.dart';
import 'package:bis/modules/estate_search/estate_search_page.dart';
import 'package:bis/modules/home/home_page.dart';
import 'package:bis/modules/login/login_page.dart';
import 'package:bis/modules/order/customer_search/customer_search_page.dart';
import 'package:bis/modules/order/finish_order/finish_order_page.dart';
import 'package:bis/modules/order/order_item/order_item_page.dart';
import 'package:bis/modules/order/order_page.dart';
import 'package:bis/modules/order/orders_page.dart';
import 'package:bis/modules/order/payment_term_search/payment_term_search_page.dart';
import 'package:bis/modules/order/price_list_search/price_list_search_page.dart';
import 'package:bis/modules/order/product_search/product_search_page.dart';
import 'package:bis/modules/order/unit_search/unit_search_page.dart';
import 'package:bis/modules/order_type_search/order_type_search_page.dart';
import 'package:bis/modules/sales/sales_page.dart';
import 'package:bis/modules/settings/settings_page.dart';
import 'package:bis/modules/splash/splash_page.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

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
      localizationsDelegates: [GlobalMaterialLocalizations.delegate],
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
        '/settings': (context) => SettingsPage(),
        '/home': (context) => HomePage(),
        '/unit_search': (context) => UnitSearchPage(),
        '/customer_search': (context) => CustomerSearchPage(
            arguments: ModalRoute.of(context)!.settings.arguments
                as Map<String, dynamic>),
        '/price_list_search': (context) => PriceListSearchPage(
            arguments: ModalRoute.of(context)!.settings.arguments
                as Map<String, dynamic>),
        '/payment_term_search': (context) => PaymentTermSearchPage(
            arguments: ModalRoute.of(context)!.settings.arguments
                as Map<String, dynamic>),
        '/product_search': (context) => ProductSearchPage(
            arguments: ModalRoute.of(context)!.settings.arguments
                as Map<String, dynamic>),
        '/order_item': (context) => OrderItemPage(
            arguments: ModalRoute.of(context)!.settings.arguments
                as Map<String, dynamic>),
        '/order': (context) => OrderPage(
            arguments: ModalRoute.of(context)!.settings.arguments
                as Map<String, dynamic>),
        '/finish_order': (context) => FinishOrderPage(
            orderId: ModalRoute.of(context)!.settings.arguments as int),
        '/customers': (context) => CustomersPage(),
        '/customer_register': (context) => CustomerRegisterPage(
            customer: ModalRoute.of(context)!.settings.arguments as Customer?),
        '/orders': (context) => OrdersPage(),
        '/sales': (context) => SalesPage(),
        '/search_customer': (context) => CustomerSearchPage2(),
        '/search_company_unit': (context) => CompanyUnitSearchPage(),
        '/search_order_type': (context) => OrderTypeSearchPage(),
        '/search_estate': (context) => EstateSearchPage(),
        '/search_city': (context) => CitySearchPage(
              uf: ModalRoute.of(context)!.settings.arguments as String?,
            )
      },
    );
  }
}
