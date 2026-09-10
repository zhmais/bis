import 'package:bis/shared/utils/platform_info.dart';

import 'package:bis/apis/app/methods/get_orders_items.dart';
import 'package:bis/modules/sales_items/sales_items_arguments.dart';
import 'package:bis/modules/sales_items/sales_items_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
import 'package:bis/shared/widgets/divider/horizontal_divider.dart';
import 'package:bis/shared/widgets/sale_item_list_tile/sale_item_list_tile.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class SalesItemsPage extends StatefulWidget {
  final SalesItemsArguments arguments;
  const SalesItemsPage({Key? key, required this.arguments}) : super(key: key);

  @override
  _SalesItemsPageState createState() => _SalesItemsPageState();
}

class _SalesItemsPageState extends State<SalesItemsPage> {
  late SalesItemsController controller;

  @override
  void initState() {
    controller = SalesItemsController(widget.arguments);
    //controller.init();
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
      body: FutureBuilder(
        future: controller.init(),
        builder: (_, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  color: AppMaterialColors.paoloVeroneseGreen[50],
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 4, top: 8, left: 8, right: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Unidade', style: TextStyles.listLabel),
                                Text('${controller.arguments.order.companyUnitId} - ${controller.arguments.order.companyUnitSocialName}', style: TextStyles.listContentLarge),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Representante', style: TextStyles.listLabel),
                                Text('${controller.arguments.order.representativeId} - ${controller.arguments.order.representativeName}', style: TextStyles.listContentLarge),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Cliente', style: TextStyles.listLabel),
                                Text('${controller.arguments.order.customerId} - ${controller.arguments.order.partnerName}', style: TextStyles.listContentLarge),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Data', style: TextStyles.listLabel),
                                  Text(controller.arguments.order.issueDate == null ? '' : DateFormat('dd-MM-yyyy').format(controller.arguments.order.issueDate!), style: TextStyles.listContentLarge),
                                ],
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Número', style: TextStyles.listLabel),
                                  Text('${controller.arguments.order.orderId}', style: TextStyles.listContentLarge),
                                ],
                              ),
                            ),
                            Expanded(
                              flex: 4,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Tipo de Movimento', style: TextStyles.listLabel),
                                  Text('${controller.arguments.order.type} - ${controller.arguments.order.typeName}', style: TextStyles.listContentLarge),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4),
                        Visibility(
                          visible: controller.arguments.order.invoiceKey != null,
                          child: GestureDetector(
                            onTap: () {
                              Clipboard.setData(ClipboardData(text: '${controller.arguments.order.invoiceKey}'));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('✅ Chave de acesso copiada com sucesso!', textAlign: TextAlign.center),
                                ),
                              );
                            },
                            child: Row(
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Chave Acesso Nota', style: TextStyles.listLabel),
                                    SizedBox(
                                      width: MediaQuery.of(context).size.width - 20,
                                      child: FittedBox(
                                        fit: BoxFit.cover,
                                        child: Text('${controller.arguments.order.invoiceKey}', style: TextStyles.listContentLarge),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 0),
                  child: HorizontalDivider(),
                ),
                Expanded(
                  child: StreamBuilder<List<OrderItemsResponse>?>(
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
                                    return SaleItemListTile(orderItem: e!);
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
            );
          } else {
            return Center(
              child: isIOS ? CupertinoActivityIndicator() : CircularProgressIndicator(),
            );
          }
        },
      ),
    );
  }
}
