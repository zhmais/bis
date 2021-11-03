import 'package:bis/modules/customer_search/customer_search_arguments.dart';
import 'package:bis/modules/home/home_controller.dart';
import 'package:bis/modules/home/home_header.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_images.dart';
import 'package:bis/shared/widgets/dashboard_item/dashboard_item.dart';
import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final controller = HomeController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance!
        .addPostFrameCallback((_) => controller.updateCache(context));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeHeader(context: context),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(0),
              children: [
                DashboardItem(
                  imageAssetPath: AppImages.people,
                  label: 'Clientes',
                  onTap: () => Navigator.pushNamed(context, '/search_customer',
                      arguments: CustomerSearchArguments(
                          onSelectPushToRoute: '/customer_register')),
                ),
                DottedLine(
                  dashColor: AppColors.caribbeanGreen,
                  dashLength: 2,
                ),
                DashboardItem(
                  imageAssetPath: AppImages.list,
                  label: 'Pedidos',
                  onTap: () => Navigator.pushNamed(context, '/orders'),
                ),
                DottedLine(
                  dashColor: AppColors.caribbeanGreen,
                  dashLength: 2,
                ),
                DashboardItem(
                  imageAssetPath: AppImages.shoppingBag,
                  label: 'Vendas',
                  onTap: () => Navigator.pushNamed(context, '/sales'),
                ),
                DottedLine(
                  dashColor: AppColors.caribbeanGreen,
                  dashLength: 2,
                ),
                DashboardItem(
                  imageAssetPath: AppImages.attachMoney,
                  label: 'Financeiro',
                  onTap: () => ScaffoldMessenger.of(context)
                      .showSnackBar(workingSnackbar),
                ),
                DottedLine(
                  dashColor: AppColors.caribbeanGreen,
                  dashLength: 2,
                ),
                DashboardItem(
                  imageAssetPath: AppImages.trendingUp,
                  label: 'Metas',
                  onTap: () => ScaffoldMessenger.of(context)
                      .showSnackBar(workingSnackbar),
                ),
                DottedLine(
                  dashColor: AppColors.caribbeanGreen,
                  dashLength: 2,
                ),
                DashboardItem(
                  imageAssetPath: AppImages.analytics,
                  label: 'Análise',
                  onTap: () => Navigator.pushNamed(context, '/info'),
                  // onTap: () => ScaffoldMessenger.of(context)
                  //     .showSnackBar(workingSnackbar),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  SnackBar get workingSnackbar => SnackBar(
        content: Text('Em desenvolvimento.'),
        action: SnackBarAction(
          label: 'Ok',
          onPressed: () {},
        ),
      );
}
