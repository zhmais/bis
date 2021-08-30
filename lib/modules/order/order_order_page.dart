import 'dart:io';

import 'package:bis/modules/order/order_order_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/widgets/order_item_list_tile/order_item_list_tile.dart';
import 'package:bis/shared/widgets/set_buttons/set_label_buttons.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class OrderOrderPage extends StatefulWidget {
  final Map<String, dynamic> arguments;
  const OrderOrderPage({Key? key, required this.arguments}) : super(key: key);

  @override
  _OrderOrderPageState createState() => _OrderOrderPageState();
}

class _OrderOrderPageState extends State<OrderOrderPage> {
  late OrderOrderController controller;

  @override
  void initState() {
    controller = OrderOrderController(widget.arguments);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text('Pedido'),
      ),
      body: FutureBuilder(
        future: controller.init(),
        builder: (_, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  dense: true,
                  visualDensity: VisualDensity.compact,
                  leading: Icon(Icons.business_rounded),
                  title: Text(
                    '${controller.companyUnit.fantasyName}',
                    style: TextStyles.inputTitle,
                  ),
                ),
                ListTile(
                  dense: true,
                  visualDensity: VisualDensity.compact,
                  leading: Icon(Icons.storefront_rounded),
                  title: Text(
                    '${controller.customer.fantasyName}',
                    style: TextStyles.inputTitle,
                  ),
                ),
                ListTile(
                  dense: true,
                  visualDensity: VisualDensity.compact,
                  leading: Icon(Icons.price_change_rounded),
                  title: Text(
                    '${controller.priceList.name}',
                    style: TextStyles.inputTitle,
                  ),
                ),
                ListTile(
                  dense: true,
                  visualDensity: VisualDensity.compact,
                  leading: Icon(Icons.date_range_rounded),
                  title: Text(
                    '${controller.paymentTerm.name}',
                    style: TextStyles.inputTitle,
                  ),
                ),
                Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.stroke,
                ),
                Expanded(
                  child: controller.items.isNotEmpty
                      ? ListView(
                          children: controller.items
                              .map((e) => OrderItemListTile(
                                  productName: e.productName,
                                  brandName: e.brandName,
                                  quantity: e.quantity.toInt(),
                                  unitSalePrice: e.salePrice))
                              .toList(),
                        )
                      : Center(
                          child: Text(
                            'Nenhum item incluido no pedido',
                            style: TextStyles.emptyListText,
                          ),
                        ),
                ),
              ],
            );
          } else {
            return Center(
              child: Platform.isIOS
                  ? CupertinoActivityIndicator()
                  : CircularProgressIndicator(),
            );
          }
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endTop,
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        backgroundColor: AppColors.caribbeanGreen,
        onPressed: () async {
          await controller.searchProduct(context);
          setState(() {});
        },
      ),
      bottomSheet: Container(
        color: AppMaterialColors.paoloVeroneseGreen[50],
        padding: EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Total', style: TextStyles.inputTitle),
            Text('R\$ ${controller.formatTwoDigit(controller.total)}',
                style: TextStyles.inputTitle)
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Divider(
              height: 1,
              thickness: 1,
              color: AppColors.stroke,
            ),
            SetLabelButtons(
              enableSecondaryColor: true,
              labelPrimary: "Cancelar",
              onTapPrimary: () => Navigator.pushNamedAndRemoveUntil(
                  context, '/orders', (route) => false),
              labelSecondary: "Salvar",
              onTapSecondary: () {
                final snackBar = SnackBar(
                    content: Text(
                        'Wham! Próximo passo add itens do pedido e salvar'));
                ScaffoldMessenger.of(context).showSnackBar(snackBar);
              },
            ),
          ],
        ),
      ),
    );
  }
}
