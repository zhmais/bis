import 'dart:io';

import 'package:bis/modules/order/orders_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/widgets/divider/horizontal_divider.dart';
import 'package:bis/shared/widgets/order_list_tile/order_list_tile.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({Key? key}) : super(key: key);

  @override
  _OrdersPageState createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  final controller = OrdersController();

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
        SystemUiOverlayStyle(statusBarColor: AppColors.bottleGreen));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Pedidos'),
      ),
      body: FutureBuilder(
        future: controller.init(),
        builder: (_, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return Padding(
              padding: EdgeInsets.only(top: 16),
              child: ListView.separated(
                itemCount: controller.orders.length,
                separatorBuilder: (_, __) => HorizontalDivider(),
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
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.caribbeanGreen,
        onPressed: () async {
          await controller.addOrder(context);
          setState(() {});
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
