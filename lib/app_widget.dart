import 'package:bis/modules/city_search/city_search_page.dart';
import 'package:bis/modules/company_unit_search/company_unit_search_arguments.dart';
import 'package:bis/modules/company_unit_search/company_unit_search_page.dart';
import 'package:bis/modules/customer_register/customer_register_page.dart';
import 'package:bis/modules/customer_search/customer_search_arguments.dart';
import 'package:bis/modules/customer_search/customer_search_page.dart';
import 'package:bis/modules/estate_search/estate_search_page.dart';
import 'package:bis/modules/financial/financial_arguments.dart';
import 'package:bis/modules/financial/financial_page.dart';
import 'package:bis/modules/group_search/group_search_page.dart';
import 'package:bis/modules/home/home_page.dart';
import 'package:bis/modules/info/info_page.dart';
import 'package:bis/modules/login/login_page.dart';
import 'package:bis/modules/order_register/finish_order/finish_order_arguments.dart';
import 'package:bis/modules/order_register/finish_order/finish_order_page.dart';
import 'package:bis/modules/order_register/order_arguments.dart';
import 'package:bis/modules/order_register/order_item/order_item_page.dart';
import 'package:bis/modules/order_register/order_register_page.dart';
import 'package:bis/modules/order_search/order_search_page.dart';
import 'package:bis/modules/order_type_search/order_type_search_page.dart';
import 'package:bis/modules/payment_term_search/payment_term_search_arguments.dart';
import 'package:bis/modules/payment_term_search/payment_term_search_page.dart';
import 'package:bis/modules/price_list_search/price_list_search_arguments.dart';
import 'package:bis/modules/price_list_search/price_list_search_page.dart';
import 'package:bis/modules/product_brand_search/product_brand_search_arguments.dart';
import 'package:bis/modules/product_brand_search/product_brand_search_page.dart';
import 'package:bis/modules/product_family_search/product_family_search_arguments.dart';
import 'package:bis/modules/product_family_search/product_family_search_page.dart';
import 'package:bis/modules/product_search/product_photo.dart';
import 'package:bis/modules/product_search/product_search_page.dart';
import 'package:bis/modules/region_search/region_search_page.dart';
import 'package:bis/modules/sales/sales_page.dart';
import 'package:bis/modules/sales_items/sales_items_arguments.dart';
import 'package:bis/modules/settings/settings_page.dart';
import 'package:bis/modules/splash/splash_page.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'modules/analitics/analitics_page.dart';
import 'modules/goals/goals_page.dart';
import 'modules/order_type_search/order_type_search_arguments.dart';
import 'modules/representative_search/representative_search_page.dart';
import 'modules/sales/sales_arguments.dart';
import 'modules/sales_items/sales_items_page.dart';
import 'modules/take_photo/photo_preview_page.dart';
import 'modules/take_photo/take_photo_page.dart';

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
      debugShowCheckedModeBanner: false,
      localizationsDelegates: [GlobalMaterialLocalizations.delegate],
      title: 'TH+ BIS',
      theme: ThemeData(
        primarySwatch: AppMaterialColors.paoloVeroneseGreen,
        primaryColor: AppColors.paoloVeroneseGreen,
      ),
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => SplashPage(),
        '/login': (context) => LoginPage(),
        '/settings': (context) => SettingsPage(),
        '/info': (context) => InfoPage(),
        '/home': (context) => HomePage(),
        '/price_list_search': (context) => PriceListSearchPage(
            arguments: ModalRoute.of(context)!.settings.arguments
                as PriceListSearchArguments),
        '/payment_term_search': (context) => PaymentTermSearchPage(
            arguments: ModalRoute.of(context)!.settings.arguments
                as PaymentTermSearchArguments),
        '/product_search': (context) => ProductSearchPage(
            arguments: ModalRoute.of(context)!.settings.arguments
                as Map<String, dynamic>),
        '/product_photo': (context) => ProductPhotoPage(
            link: ModalRoute.of(context)!.settings.arguments.toString()),
        '/order_item': (context) => OrderItemPage(
            arguments: ModalRoute.of(context)!.settings.arguments
                as Map<String, dynamic>),
        '/order': (context) => OrderRegisterPage(
            arguments:
                ModalRoute.of(context)!.settings.arguments as OrderArguments),
        '/finish_order': (context) => FinishOrderPage(
            arguments:
                ModalRoute.of(context)!.settings.arguments as FinishArguments),
        '/customer_register': (context) => CustomerRegisterPage(
            customer: ModalRoute.of(context)!.settings.arguments as Customer?),
        '/orders': (context) => OrderSearchPage(),
        '/sales': (context) => SalesPage(
            arguments:
                ModalRoute.of(context)!.settings.arguments as SalesArguments?),
        '/sales_items': (context) => SalesItemsPage(
            arguments: ModalRoute.of(context)!.settings.arguments
                as SalesItemsArguments),
        '/search_customer': (context) => CustomerSearchPage(
            arguments: ModalRoute.of(context)!.settings.arguments
                as CustomerSearchArguments?),
        '/search_company_unit': (context) => CompanyUnitSearchPage(
            arguments: ModalRoute.of(context)!.settings.arguments
                as CompanyUnitSearchArguments?),
        '/search_order_type': (context) => OrderTypeSearchPage(
            arguments: ModalRoute.of(context)!.settings.arguments
                as OrderTypeSearchArguments?),
        '/search_representative': (context) => RepresentativeSearchPage(),
        '/search_estate': (context) => EstateSearchPage(),
        '/search_city': (context) => CitySearchPage(
            uf: ModalRoute.of(context)!.settings.arguments as String?),
        '/search_group': (context) => GroupSearchPage(),
        '/search_region': (context) => RegionSearchPage(),
        '/search_product_brand': (context) => ProductBrandSearchPage(
            arguments: ModalRoute.of(context)!.settings.arguments
                as ProductBrandSearchArguments),
        '/search_product_family': (context) => ProductFamilySearchPage(
            arguments: ModalRoute.of(context)!.settings.arguments
                as ProductFamilySearchArguments),
        '/financials': (context) => FinancialsPage(
            arguments: ModalRoute.of(context)!.settings.arguments
                as FinancialArguments?),
        '/goals': (context) => GoalsPage(),
        '/analitics': (context) => AnaliticsPage(),
        '/take_photo': (context) => TakePhotoPage(),
        '/photo_preview': (context) => PhotoPreviewPage(
            photoPath: ModalRoute.of(context)!.settings.arguments.toString()),
      },
    );
  }
}
