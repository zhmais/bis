import 'dart:io';

import 'package:bis/modules/order_register/order_arguments.dart';
import 'package:bis/modules/order_register/order_register_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
import 'package:bis/shared/widgets/divider/horizontal_divider.dart';
import 'package:bis/shared/widgets/divider/list_divider.dart';
import 'package:bis/shared/widgets/order_item_list_tile/order_item_list_tile.dart';
import 'package:bis/shared/widgets/set_buttons/set_label_buttons.dart';
import 'package:currency_text_input_formatter/currency_text_input_formatter.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class OrderRegisterPage extends StatefulWidget {
  final OrderArguments arguments;
  const OrderRegisterPage({Key? key, required this.arguments})
      : super(key: key);

  @override
  _OrderRegisterPageState createState() => _OrderRegisterPageState();
}

class _OrderRegisterPageState extends State<OrderRegisterPage> {
  late OrderRegisterController controller;

  @override
  void initState() {
    controller = OrderRegisterController(widget.arguments);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        await controller.cancel(context);
        return true;
      },
      child: Scaffold(
        appBar: AppBarWidget(
          title: 'Pedido',
          showBackButton: !controller.canEdit,
          actions: [
            Visibility(
              visible: !controller.canEdit,
              child: IconButton(
                icon: Icon(
                  Platform.isIOS ? Icons.ios_share : Icons.share,
                  color: Colors.white,
                ),
                onPressed: () async => await controller.share(context),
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
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Unidade',
                              style: TextStyles.listLabel,
                            ),
                            Text(
                              '${controller.companyUnit.id} - ${controller.companyUnit.fantasyName}',
                              style: TextStyles.listContentLarge,
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Cliente',
                              style: TextStyles.listLabel,
                            ),
                            Text(
                              '${controller.customer.customerId} - ${controller.customer.fantasyName}',
                              style: TextStyles.listContentLarge,
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Tabela de Preço',
                                      style: TextStyles.listLabel,
                                    ),
                                    Text(
                                      '${controller.priceList.priceListId} - ${controller.priceList.name}',
                                      style: TextStyles.listContentLarge,
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Condição de Pagamento',
                                            style: TextStyles.listLabel,
                                          ),
                                          Text(
                                            '${controller.paymentTerm.paymentTermId} - ${controller.paymentTerm.name}',
                                            style: TextStyles.listContentLarge,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(left: 8),
                                      child: Container(
                                        decoration: BoxDecoration(
                                            color: controller.canEdit
                                                ? AppColors.caribbeanGreen
                                                : AppColors.stroke,
                                            borderRadius:
                                                BorderRadius.circular(4)),
                                        child: IconButton(
                                          visualDensity: VisualDensity.compact,
                                          color: Colors.white,
                                          icon: Icon(
                                              Icons.change_circle_outlined),
                                          onPressed: controller.canEdit
                                              ? () async {
                                                  await controller
                                                      .changePaymentTerm(
                                                          context);
                                                  setState(() {});
                                                }
                                              : null,
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ]),
                        Visibility(
                          visible: controller.applyPaymentTermDiscount,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller:
                                      controller.discountPercentageController,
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
                                    label: Text('Desconto (%)'),
                                    enabled: controller.canEdit,
                                    filled: !controller.canEdit,
                                    isDense: true,
                                    floatingLabelBehavior:
                                        FloatingLabelBehavior.always,
                                  ),
                                  onFieldSubmitted: (value) {
                                    controller.discountPercentageChanged(
                                        context, value);
                                    setState(() {});
                                  },
                                  onChanged: (value) {
                                    if (value.isEmpty)
                                      controller.discountPercentageController
                                          .text = '0';
                                  },
                                ),
                              ),
                              SizedBox(width: 8),
                              Expanded(child: Container()),
                            ],
                          ),
                        ),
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
                            separatorBuilder: (_, __) => ListSeparator(),
                            itemBuilder: (_, index) {
                              final e = controller.items[index];
                              return OrderItemListTile(
                                enabled: controller.canEdit,
                                orderItem: e,
                                onTap: controller.canEdit
                                    ? () async {
                                        await controller.editItem(context, e);
                                        setState(() {});
                                      }
                                    : null,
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
                  Container(
                    color: AppMaterialColors.paoloVeroneseGreen[50],
                    padding: EdgeInsets.all(8),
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
                              Utils.currencyFormatTwoDigit(
                                  controller.totalTagPrice),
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
                                  Utils.currencyFormatTwoDigit(
                                      controller.totalDiscount),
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
          child: Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FloatingActionButton(
              mini: true,
              backgroundColor: AppColors.middleBlueGreen,
              foregroundColor: AppColors.caribbeanGreen,
              child: Icon(Icons.add_rounded),
              onPressed: () async {
                await controller.addItem(context);
                setState(() {});
              },
            ),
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
      ),
    );
  }
}
