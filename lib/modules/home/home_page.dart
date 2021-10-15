import 'package:bis/modules/customer_search/customer_search_arguments.dart';
import 'package:bis/modules/home/home_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/widgets/dashboard_item/dashboard_item.dart';
import 'package:bis/shared/widgets/home_app_bar/home_app_bar_widget.dart';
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
      appBar: HomeAppBarWidget(
        logOut: () => controller.logout(context),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DashboardItem(
              icon: Icons.people_outlined,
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
              icon: Icons.list_sharp,
              label: 'Pedidos',
              onTap: () => Navigator.pushNamed(context, '/orders'),
            ),
            DottedLine(
              dashColor: AppColors.caribbeanGreen,
              dashLength: 2,
            ),
            DashboardItem(
              icon: Icons.shopping_bag_sharp,
              label: 'Vendas',
              onTap: () => Navigator.pushNamed(context, '/sales'),
            ),
            DottedLine(
              dashColor: AppColors.caribbeanGreen,
              dashLength: 2,
            ),
            DashboardItem(
              icon: Icons.attach_money_sharp,
              label: 'Financeiro',
              onTap: () =>
                  ScaffoldMessenger.of(context).showSnackBar(workingSnackbar),
            ),
            DottedLine(
              dashColor: AppColors.caribbeanGreen,
              dashLength: 2,
            ),
            DashboardItem(
              icon: Icons.trending_up_sharp,
              label: 'Metas',
              onTap: () =>
                  ScaffoldMessenger.of(context).showSnackBar(workingSnackbar),
            ),
            DottedLine(
              dashColor: AppColors.caribbeanGreen,
              dashLength: 2,
            ),
            DashboardItem(
              icon: Icons.analytics_sharp,
              label: 'Análise',
              onTap: () =>
                  ScaffoldMessenger.of(context).showSnackBar(workingSnackbar),
            ),
          ],
        ),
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
