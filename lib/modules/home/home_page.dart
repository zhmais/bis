import 'package:bis/modules/customer_search/customer_search_arguments.dart';
import 'package:bis/modules/home/home_controller.dart';
import 'package:bis/modules/home/home_header.dart';
import 'package:bis/shared/themes/app_images.dart';
import 'package:bis/shared/widgets/dashboard_item/dashboard_item.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final controller = HomeController();
  int _headerTick = 0;

  void _refreshHeader() {
    if (mounted) setState(() => _headerTick++);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => controller.updateCache(context));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeHeader(key: ValueKey(_headerTick), context: context),
          Expanded(
            child: ListView(
              padding:
                  const EdgeInsets.symmetric(horizontal: 70.0, vertical: 20.0),
              children: [
                DashboardItem(
                  imageAssetPath: AppImages.people,
                  label: 'Clientes',
                  onTap: () async {
                    await Navigator.pushNamed(context, '/search_customer',
                        arguments: CustomerSearchArguments(
                            onSelectPushToRoute: '/customer_register'));
                    if (mounted) _refreshHeader();
                  },
                ),
                DashboardItem(
                  imageAssetPath: AppImages.list,
                  label: 'Pedidos',
                  onTap: () async {
                    await Navigator.pushNamed(context, '/orders');
                    if (mounted) _refreshHeader();
                  },
                ),
                DashboardItem(
                  imageAssetPath: AppImages.shoppingBag,
                  label: 'Vendas',
                  onTap: () async {
                    await Navigator.pushNamed(context, '/sales');
                    if (mounted) _refreshHeader();
                  },
                ),
                DashboardItem(
                  imageAssetPath: AppImages.attachMoney,
                  label: 'Financeiro',
                  onTap: () async {
                    await Navigator.pushNamed(context, '/financials');
                    if (mounted) _refreshHeader();
                  },
                ),
                DashboardItem(
                  imageAssetPath: AppImages.trendingUp,
                  label: 'Metas',
                  onTap: () async {
                    await Navigator.pushNamed(context, '/goals');
                    if (mounted) _refreshHeader();
                  },
                ),
                DashboardItem(
                  imageAssetPath: AppImages.analytics,
                  label: 'Análise',
                  onTap: () async {
                    await Navigator.pushNamed(context, '/analitics');
                    if (mounted) _refreshHeader();
                  },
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
