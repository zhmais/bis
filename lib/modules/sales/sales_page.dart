import 'dart:io';

import 'package:bis/apis/app/methods/get_orders.dart';
import 'package:bis/modules/sales/sales_controller.dart';
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_icons.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
import 'package:bis/shared/widgets/divider/horizontal_divider.dart';
import 'package:bis/shared/widgets/sale_list_tile/sale_list_tile.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class SalesPage extends StatefulWidget {
  const SalesPage({Key? key}) : super(key: key);

  @override
  _SalesPageState createState() => _SalesPageState();
}

class _SalesPageState extends State<SalesPage> {
  final controller = SalesController();

  @override
  void initState() {
    controller.init();
    super.initState();
  }

  @override
  void dispose() {
    controller.closeStream();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarWidget(title: 'Vendas'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    GestureDetector(
                      onTap: () => controller.searchCustomer(context),
                      child: TextField(
                        controller: controller.customerController,
                        enabled: false,
                        decoration: InputDecoration(
                          labelText: 'Cliente',
                          floatingLabelBehavior: FloatingLabelBehavior.always,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => controller.clearCustomer(),
                      icon: AppIcons.clearSearch,
                    )
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          GestureDetector(
                            onTap: () => Settings.instance.isSingleCompany
                                ? null
                                : controller.searchCompanyUnit(context),
                            child: TextField(
                              controller: controller.companyUnitController,
                              enabled: false,
                              decoration: InputDecoration(
                                  labelText: 'Unidade',
                                  floatingLabelBehavior:
                                      FloatingLabelBehavior.always),
                            ),
                          ),
                          Visibility(
                            visible: !Settings.instance.isSingleCompany,
                            child: IconButton(
                              onPressed: () => controller.clearCompanyUnit(),
                              icon: AppIcons.clearSearch,
                            ),
                          )
                        ],
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          GestureDetector(
                            onTap: () => controller.searchOrderType(context),
                            child: TextField(
                              controller: controller.orderTypeController,
                              enabled: false,
                              decoration: InputDecoration(
                                labelText: 'Tipo de Movimento',
                                floatingLabelBehavior:
                                    FloatingLabelBehavior.always,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => controller.clearOrderType(),
                            icon: AppIcons.clearSearch,
                          )
                        ],
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          GestureDetector(
                            onTap: () => controller.setInitialDate(context),
                            child: TextField(
                              controller: controller.initDateController,
                              enabled: false,
                              decoration: InputDecoration(
                                labelText: 'Data Inicial',
                                floatingLabelBehavior:
                                    FloatingLabelBehavior.always,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => controller.clearInitialDate(),
                            icon: AppIcons.clearSearch,
                          )
                        ],
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          GestureDetector(
                            onTap: () => controller.setFinalDate(context),
                            child: TextField(
                              controller: controller.finalDateController,
                              enabled: false,
                              decoration: InputDecoration(
                                labelText: 'Data Final',
                                floatingLabelBehavior:
                                    FloatingLabelBehavior.always,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => controller.clearFinalDate(),
                            icon: AppIcons.clearSearch,
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<OrderResponse>?>(
              stream: controller.stream,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return snapshot.data?.isNotEmpty ?? true
                      ? Column(
                          children: [
                            Expanded(
                              child: ListView.separated(
                                  itemCount: snapshot.data?.length ?? 0,
                                  separatorBuilder: (_, __) =>
                                      HorizontalDivider(),
                                  itemBuilder: (context, index) {
                                    final e = snapshot.data?[index];
                                    return SaleListTile(order: e!);
                                  }),
                            ),
                            Container(
                              color: AppMaterialColors.paoloVeroneseGreen[50],
                              padding: EdgeInsets.all(8),
                              child: Row(
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Resultados',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppColors.heading,
                                        ),
                                      ),
                                      Text(
                                        '${controller.results}',
                                        style: TextStyles.inputTitle,
                                      )
                                    ],
                                  ),
                                  Expanded(
                                    child: Center(
                                      heightFactor: 0,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'Total Bruto',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: AppColors.heading,
                                            ),
                                          ),
                                          Text(
                                            Utils.currencyFormatTwoDigit(
                                                controller.totalGross),
                                            style: TextStyles.inputTitle,
                                          )
                                        ],
                                      ),
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                        Utils.currencyFormatTwoDigit(
                                            controller.total),
                                        style: TextStyles.inputTitle,
                                      )
                                    ],
                                  ),
                                ],
                              ),
                            )
                          ],
                        )
                      : Center(
                          child: Text(
                            'Nenhuma venda encontrada',
                            style: TextStyles.emptyListText,
                          ),
                        );
                } else {
                  return Center(
                    child: Platform.isIOS
                        ? CupertinoActivityIndicator(radius: 22)
                        : CircularProgressIndicator(),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
