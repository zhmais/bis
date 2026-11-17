import 'package:bis/shared/utils/platform_info.dart';

import 'package:bis/apis/app/methods/get_orders.dart';
import 'package:bis/modules/sales/sales_arguments.dart';
import 'package:bis/modules/sales/sales_controller.dart';
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_icons.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:bis/shared/layout/desktop_layout.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
import 'package:bis/shared/widgets/app_scaffold/app_scaffold.dart';
import 'package:bis/shared/widgets/divider/horizontal_divider.dart';
import 'package:bis/shared/widgets/sale_list_tile/sale_list_tile.dart';
import 'package:bis/shared/widgets/sort_option_bar/sort_option_bar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class SalesPage extends StatefulWidget {
  final SalesArguments? arguments;
  const SalesPage({Key? key, this.arguments}) : super(key: key);

  @override
  _SalesPageState createState() => _SalesPageState();
}

class _SalesPageState extends State<SalesPage> {
  final controller = SalesController();

  @override
  void initState() {
    controller.init(widget.arguments);
    super.initState();
  }

  @override
  void dispose() {
    controller.closeStream();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBarWidget(title: 'Vendas'),
      body: Column(
        children: [
          Container(
            color: AppMaterialColors.paoloVeroneseGreen[50],
            child: Padding(
              padding: const EdgeInsets.only(left: 8, right: 8, bottom: 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            GestureDetector(
                              onTap: () => Settings.instance.isSingleCompany ? null : controller.searchCompanyUnit(context),
                              child: TextField(
                                controller: controller.companyUnitController,
                                style: TextStyles.listContentLarge,
                                enabled: false,
                                decoration: InputDecoration(
                                  labelText: 'Unidade',
                                  labelStyle: TextStyles.listLabelBold,
                                  floatingLabelBehavior: FloatingLabelBehavior.always,
                                ),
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
                        flex: 5,
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            GestureDetector(
                              onTap: () => controller.searchOrderType(context),
                              child: TextField(
                                controller: controller.orderTypeController,
                                style: TextStyles.listContentLarge,
                                enabled: false,
                                decoration: InputDecoration(
                                  labelText: 'Tipo de Movimento',
                                  labelStyle: TextStyles.listLabelBold,
                                  floatingLabelBehavior: FloatingLabelBehavior.always,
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
                  const SizedBox(height: DesktopMetrics.floatingLabelGap),
                  Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            GestureDetector(
                              onTap: () => controller.searchCustomer(context),
                              child: TextField(
                                controller: controller.customerController,
                                enabled: false,
                                style: TextStyles.listContentLarge,
                                decoration: InputDecoration(
                                  labelText: 'Cliente',
                                  labelStyle: TextStyles.listLabelBold,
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
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        flex: 5,
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            GestureDetector(
                              onTap: () => controller.searchRepresentantive(context),
                              child: TextField(
                                controller: controller.representativeController,
                                style: TextStyles.listContentLarge,
                                enabled: false,
                                decoration: InputDecoration(
                                  labelText: 'Representante',
                                  labelStyle: TextStyles.listLabelBold,
                                  floatingLabelBehavior: FloatingLabelBehavior.always,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => controller.clearRepresentative(),
                              icon: AppIcons.clearSearch,
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: DesktopMetrics.floatingLabelGap),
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
                                style: TextStyles.input,
                                enabled: false,
                                decoration: InputDecoration(
                                  labelText: 'Data Inicial',
                                  labelStyle: TextStyles.listLabelBold,
                                  floatingLabelBehavior: FloatingLabelBehavior.always,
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
                                style: TextStyles.input,
                                enabled: false,
                                decoration: InputDecoration(
                                  labelText: 'Data Final',
                                  labelStyle: TextStyles.listLabelBold,
                                  floatingLabelBehavior: FloatingLabelBehavior.always,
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
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
            child: SortOptionBar<SalesSortOption>(
              currentLabel: controller.sortOption.label,
              options: SalesSortOption.values,
              labelOf: (option) => option.label,
              isSelected: (option) => option == controller.sortOption,
              onSelected: (option) {
                controller.setSortOption(option);
                setState(() {});
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<List<OrderResponse>?>(
              stream: controller.stream,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  if (snapshot.data?.isNotEmpty == true) {
                    return Column(
                      children: [
                        Expanded(
                          child: ListView.separated(
                            itemCount: snapshot.data?.length ?? 0,
                            separatorBuilder: (_, __) => HorizontalDivider(color: Colors.grey[200], height: 16),
                            itemBuilder: (context, index) {
                              final e = snapshot.data?[index];
                              return SaleListTile(
                                order: e!,
                                onTap: () async {
                                  await controller.openSale(context, e);
                                  setState(() {});
                                },
                              );
                            },
                          ),
                        ),
                        Container(
                          color: AppMaterialColors.paoloVeroneseGreen[50],
                          padding: EdgeInsets.all(8),
                          child: Row(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('Resultados', style: TextStyle(fontSize: 12, color: AppColors.heading)),
                                  Text('${controller.results}', style: TextStyles.inputTitle),
                                ],
                              ),
                              Expanded(
                                child: Center(
                                  heightFactor: 0,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text('Total Bruto', style: TextStyle(fontSize: 12, color: AppColors.heading)),
                                      Text(Utils.currencyFormatTwoDigit(controller.totalGross), style: TextStyles.inputTitle),
                                    ],
                                  ),
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('Total Liquido', style: TextStyle(fontSize: 12, color: AppColors.heading)),
                                  Text(Utils.currencyFormatTwoDigit(controller.total), style: TextStyles.inputTitle),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  } else {
                    return Center(child: Text('Nenhuma venda encontrada', style: TextStyles.emptyListText));
                  }
                } else {
                  return Center(child: isIOS ? CupertinoActivityIndicator(radius: 22) : CircularProgressIndicator());
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
