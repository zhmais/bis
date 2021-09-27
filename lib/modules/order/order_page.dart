import 'dart:io';

import 'package:bis/modules/order/order_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_symbols.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:bis/shared/widgets/divider/horizontal_divider.dart';
import 'package:bis/shared/widgets/order_item_list_tile/order_item_list_tile_2.dart';
import 'package:bis/shared/widgets/set_buttons/set_label_buttons.dart';
import 'package:currency_text_input_formatter/currency_text_input_formatter.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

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
        actions: [
          Visibility(
            visible: !controller.canEdit,
            child: IconButton(
              icon: Icon(Platform.isIOS ? Icons.ios_share : Icons.share),
              onPressed: () {
                Share.share(controller.shareText());
              },
            ),
          )
        ],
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
                  child: TextFormField(
                    controller: TextEditingController()
                      ..text =
                          '${controller.companyUnit.id} ${AppSymbols.bullet} ${controller.companyUnit.fantasyName}',
                    minLines: 1,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'Unidade',
                      enabled: false,
                      isDense: true,
                      floatingLabelBehavior: FloatingLabelBehavior.always,
                      border: InputBorder.none,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextFormField(
                    controller: TextEditingController()
                      ..text =
                          '${controller.customer.customerId} ${AppSymbols.bullet} ${controller.customer.fantasyName}',
                    minLines: 1,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'Cliente',
                      enabled: false,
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
                        child: TextFormField(
                          controller: TextEditingController()
                            ..text =
                                '${controller.priceList.priceListId} ${AppSymbols.bullet} ${controller.priceList.name}',
                          minLines: 1,
                          maxLines: 3,
                          decoration: InputDecoration(
                            labelText: 'Tabela de Preço',
                            enabled: false,
                            isDense: true,
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: TextEditingController()
                            ..text =
                                '${controller.paymentTerm.paymentTermId} ${AppSymbols.bullet} ${controller.paymentTerm.name}',
                          minLines: 1,
                          maxLines: 3,
                          decoration: InputDecoration(
                            labelText: 'Condição de Pagamento',
                            enabled: false,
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: controller.discountPercentageController,
                          textAlign: TextAlign.end,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            CurrencyTextInputFormatter(
                              locale: 'pt_BR',
                              name: '',
                              decimalDigits: 2,
                            )
                          ],
                          decoration: InputDecoration(
                            labelText: 'Desconto (%)',
                            enabled: controller.canEdit,
                            filled: !controller.canEdit,
                            isDense: true,
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                          ),
                          onFieldSubmitted: (value) {
                            controller.discountPercentageChanged(value);
                            setState(() {});
                          },
                          onChanged: (value) {
                            if (value.isEmpty)
                              controller.discountPercentageController.text =
                                  '0';
                          },
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(child: Container()),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: HorizontalDivider(),
                ),
                Expanded(
                  child: controller.items.isNotEmpty
                      ? ListView.separated(
                          itemCount: controller.items.length,
                          separatorBuilder: (_, __) => HorizontalDivider(),
                          itemBuilder: (_, index) {
                            final e = controller.items[index];
                            return OrderItemListTile2(
                              enabled: controller.canEdit,
                              orderItem: e,
                              onTap: () async {
                                await controller.editItem(context, e);
                                setState(() {});
                              },
                              onDismissed: (direction) async {
                                await controller.removeItem(e);
                                setState(() {});
                              },
                            );
                          },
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
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Total Tabela',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.heading,
                  ),
                ),
                Text(
                  Utils.currencyFormatTwoDigit(controller.totalTagPrice),
                  style: TextStyles.inputTitle,
                )
              ],
            ),
            Expanded(
              child: Center(
                heightFactor: 0,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Total Desconto',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.heading,
                      ),
                    ),
                    Text(
                      Utils.currencyFormatTwoDigit(controller.totalDiscount),
                      style: TextStyles.inputTitle,
                    )
                  ],
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Total Liquido',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.heading,
                  ),
                ),
                Text(
                  Utils.currencyFormatTwoDigit(controller.total),
                  style: TextStyles.inputTitle,
                )
              ],
            ),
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
