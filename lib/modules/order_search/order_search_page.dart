import 'dart:io';

import 'package:bis/modules/order_search/order_search_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
import 'package:bis/shared/widgets/divider/list_divider.dart';
import 'package:bis/shared/widgets/order_list_tile/order_list_tile.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class OrderSearchPage extends StatefulWidget {
  const OrderSearchPage({Key? key}) : super(key: key);

  @override
  _OrderSearchPageState createState() => _OrderSearchPageState();
}

class _OrderSearchPageState extends State<OrderSearchPage> {
  final controller = OrderSearchController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBarWidget(title: 'Pedidos'),
      body: FutureBuilder(
        future: controller.init(),
        builder: (_, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return Padding(
              padding: EdgeInsets.only(top: 16),
              child: ListView.separated(
                itemCount: controller.orders.length,
                separatorBuilder: (_, __) => ListSeparator(),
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
            );
          } else {
            return Container(
              child: Center(
                child: Platform.isIOS
                    ? CupertinoActivityIndicator()
                    : CircularProgressIndicator(),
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
