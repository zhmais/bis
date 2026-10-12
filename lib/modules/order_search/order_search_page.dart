import 'package:bis/shared/utils/platform_info.dart';

import 'package:bis/modules/order_search/order_search_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/layout/desktop_layout.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
import 'package:bis/shared/widgets/app_scaffold/app_scaffold.dart';
import 'package:bis/shared/widgets/order_list_tile/order_list_tile.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class OrderSearchPage extends StatefulWidget {
  final bool todayOnly;

  const OrderSearchPage({Key? key, this.todayOnly = false}) : super(key: key);

  @override
  _OrderSearchPageState createState() => _OrderSearchPageState();
}

class _OrderSearchPageState extends State<OrderSearchPage> {
  late final OrderSearchController controller = OrderSearchController(todayOnly: widget.todayOnly);

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: AppColors.background,
      appBar: AppBarWidget(title: widget.todayOnly ? 'Pedidos de hoje' : 'Pedidos'),
      body: FutureBuilder(
        future: controller.init(),
        builder: (_, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return Column(
              children: [
                const DesktopTableHeader(cells: [
                  DesktopHeaderCell('Cliente', flex: 4),
                  DesktopHeaderCell('Movimento', flex: 3),
                  DesktopHeaderCell('Data', flex: 2),
                  DesktopHeaderCell('Situação', width: 168),
                  DesktopHeaderCell('Total', width: 120),
                ]),
                Expanded(
                  child: controller.orders.isEmpty
                      ? Center(
                          child: Text(
                            widget.todayOnly ? 'Nenhum pedido hoje.' : 'Nenhum pedido.',
                            style: TextStyle(fontSize: 16, color: AppColors.grey),
                          ),
                        )
                      : Padding(
                          padding: EdgeInsets.only(top: DesktopMetrics.active ? 0 : 16),
                          child: ListView.separated(
                            itemCount: controller.orders.length,
                            separatorBuilder: (_, __) => Divider(),
                            itemBuilder: (_, index) {
                              final e = controller.orders[index];
                              return OrderListTile(
                                order: e,
                                onTap: () async {
                                  await controller.openOrder(context, e);
                                  setState(() {});
                                },
                              );
                            },
                          ),
                        ),
                ),
              ],
            );
          } else {
            return Container(
              child: Center(
                child: isIOS ? CupertinoActivityIndicator() : CircularProgressIndicator(),
              ),
            );
          }
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endTop,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(right: 16),
        child: FloatingActionButton(
          mini: true,
          backgroundColor: AppColors.middleBlueGreen,
          foregroundColor: AppColors.caribbeanGreen,
          child: Icon(Icons.add_rounded),
          onPressed: () async {
            await controller.addOrder(context);
            setState(() {});
          },
        ),
      ),
    );
  }
}
