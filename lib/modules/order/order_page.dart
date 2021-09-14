import 'dart:io';

import 'package:bis/modules/order/order_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:bis/shared/widgets/dismissible_background/dismissible_background.dart';
import 'package:bis/shared/widgets/numeric_text_form_field/numeric_text_form_field.dart';
import 'package:bis/shared/widgets/order_item_list_tile/order_item_list_tile.dart';
import 'package:bis/shared/widgets/set_buttons/set_label_buttons.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class OrderPage extends StatefulWidget {
  final Map<String, dynamic> arguments;
  const OrderPage({Key? key, required this.arguments}) : super(key: key);

  @override
  _OrderPageState createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  late OrderController controller;

  @override
  void initState() {
    controller = OrderController(widget.arguments);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !controller.canEdit,
        title: Text('Pedido'),
      ),
      body: FutureBuilder(
        future: controller.init(),
        builder: (_, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    controller: TextEditingController()
                      ..text = controller.companyUnit.fantasyName,
                    enabled: false,
                    minLines: 1,
                    maxLines: 2,
                    style: TextStyles.input,
                    decoration: InputDecoration(
                      labelText: 'Unidade',
                      isDense: true,
                      floatingLabelBehavior: FloatingLabelBehavior.always,
                      border: InputBorder.none,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    controller: TextEditingController()
                      ..text = controller.customer.fantasyName,
                    enabled: false,
                    minLines: 1,
                    maxLines: 2,
                    style: TextStyles.input,
                    decoration: InputDecoration(
                      labelText: 'Cliente',
                      isDense: true,
                      floatingLabelBehavior: FloatingLabelBehavior.always,
                      border: InputBorder.none,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: TextEditingController()
                            ..text = controller.priceList.name,
                          enabled: false,
                          minLines: 1,
                          maxLines: 3,
                          style: TextStyles.input,
                          decoration: InputDecoration(
                            labelText: 'Tabela de Preço',
                            isDense: true,
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: TextEditingController()
                            ..text = controller.paymentTerm.name,
                          enabled: false,
                          minLines: 1,
                          maxLines: 3,
                          style: TextStyles.input,
                          decoration: InputDecoration(
                            labelText: 'Condição de Pagamento',
                            isDense: true,
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: NumericTextFormField(
                          controller: controller.discountPercentageController,
                          enabled: controller.canEdit,
                          labelText: 'Desconto (%)',
                          isDense: true,
                          decimals: 2,
                          onFieldSubmitted: (value) {
                            controller.discountPercentageChanged(value);
                            setState(() {});
                          },
                        ),
                      ),
                      Expanded(child: Container()),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.stroke,
                  ),
                ),
                Expanded(
                  child: controller.items.isNotEmpty
                      ? ListView(
                          children: controller.items
                              .map((e) => InkWell(
                                    onTap: controller.canEdit
                                        ? () async {
                                            await controller.editItem(
                                                context, e);
                                            setState(() {});
                                          }
                                        : null,
                                    child: controller.canEdit
                                        ? Dismissible(
                                            key: Key(e.hashCode.toString()),
                                            direction:
                                                DismissDirection.endToStart,
                                            background: DismissibleBackground(),
                                            onDismissed: (direction) async {
                                              await controller.removeItem(e);
                                              setState(() {});
                                            },
                                            child: OrderItemListTile(
                                                productName: e.productName,
                                                brandName: e.brandName,
                                                quantity: e.quantity.toInt(),
                                                unitSalePrice: e.salePrice),
                                          )
                                        : OrderItemListTile(
                                            productName: e.productName,
                                            brandName: e.brandName,
                                            quantity: e.quantity.toInt(),
                                            unitSalePrice: e.salePrice),
                                  ))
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
      floatingActionButton: Visibility(
        visible: controller.canEdit,
        child: FloatingActionButton(
          child: Icon(Icons.add),
          backgroundColor: AppColors.caribbeanGreen,
          onPressed: () async {
            await controller.addItem(context);
            setState(() {});
          },
        ),
      ),
      bottomSheet: Container(
        color: AppMaterialColors.paoloVeroneseGreen[50],
        padding: EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Total', style: TextStyles.inputTitle),
            Text('${Utils.currencyFormatTwoDigit(controller.total)}',
                style: TextStyles.inputTitle)
          ],
        ),
      ),
      bottomNavigationBar: Visibility(
        visible: controller.canEdit,
        child: SafeArea(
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
                onTapPrimary: () => controller.cancel(context),
                labelSecondary: "Finalizar",
                onTapSecondary: () async => await controller.finish(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
