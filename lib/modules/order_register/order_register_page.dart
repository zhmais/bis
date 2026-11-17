import 'package:bis/shared/layout/desktop_layout.dart';
import 'package:bis/shared/utils/platform_info.dart';

import 'package:bis/modules/order_register/order_arguments.dart';
import 'package:bis/modules/order_register/order_register_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:bis/shared/utils/user_facing_error.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
import 'package:bis/shared/widgets/divider/horizontal_divider.dart';
import 'package:bis/shared/widgets/divider/list_divider.dart';
import 'package:bis/shared/widgets/order_item_list_tile/order_item_list_tile.dart';
import 'package:bis/shared/widgets/set_buttons/set_label_buttons.dart';
import 'package:currency_text_input_formatter/currency_text_input_formatter.dart';
import 'package:flutter/cupertino.dart';
import 'package:bis/shared/widgets/app_scaffold/app_scaffold.dart';
import 'package:flutter/material.dart';

class OrderRegisterPage extends StatefulWidget {
  final OrderArguments arguments;
  const OrderRegisterPage({Key? key, required this.arguments}) : super(key: key);

  @override
  _OrderRegisterPageState createState() => _OrderRegisterPageState();
}

class _OrderRegisterPageState extends State<OrderRegisterPage> {
  late OrderRegisterController controller;
  late final Future<void> _initFuture;

  @override
  void initState() {
    controller = OrderRegisterController(widget.arguments);
    _initFuture = controller.init();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !controller.canEdit,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        await controller.cancel(context);
      },
      child: AppScaffold(
        appBar: AppBarWidget(
          title: 'Pedido',
          //showBackButton: !controller.canEdit,
          onWillPop: true,
          actions: [
            //Copy
            Visibility(
              visible: !controller.canEdit || widget.arguments.order.type == 'O',
              child: IconButton(
                tooltip: 'Copiar',
                icon: Icon(
                  Icons.copy_sharp,
                  color: Colors.white,
                ),
                onPressed: () async => await controller.copy(context),
              ),
            ),

            //Pdf
            Visibility(
              visible: !controller.canEdit,
              child: IconButton(
                tooltip: 'Compartilhar',
                icon: Icon(
                  isIOS ? Icons.ios_share : Icons.share,
                  color: Colors.white,
                ),
                onPressed: () async => await controller.share(context),
              ),
            ),

            //Vendas
            Visibility(
              visible: controller.canEdit,
              child: IconButton(
                tooltip: 'Vendas do cliente',
                icon: Icon(
                  Icons.shopping_cart,
                  color: Colors.white,
                ),
                onPressed: () async => await controller.sales(context),
              ),
            ),

            //Financeiro
            IconButton(
              tooltip: 'Financeiro do cliente',
              icon: Icon(
                Icons.monetization_on_rounded,
                color: Colors.white,
              ),
              onPressed: () async => await controller.financials(context),
            ),
          ],
        ),
        body: FutureBuilder(
          future: _initFuture,
          builder: (_, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    UserFacingError.message(
                      snapshot.error,
                      fallback: 'Não foi possível abrir este pedido. Tente novamente.',
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyles.listContentLarge,
                  ),
                ),
              );
            }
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
                          //Unidade
                          Visibility(
                            visible: false,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Unidade',
                                  style: TextStyles.listLabel,
                                ),
                                Text(
                                  '${controller.companyUnitLabel}',
                                  style: TextStyles.listContentLarge,
                                ),
                                SizedBox(
                                  height: 8,
                                )
                              ],
                            ),
                          ),
                          //Cliente
                          Visibility(
                            visible: true,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Cliente',
                                  style: TextStyles.listLabel,
                                ),
                                Text(
                                  '${controller.customerLabel}',
                                  style: TextStyles.listContentLarge,
                                ),
                                SizedBox(
                                  height: 8,
                                )
                              ],
                            ),
                          ),
                          DesktopFieldPair(
                            first: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                          //Tipo de Movimento
                          Row(
                            children: [
                              Expanded(
                                flex: 8,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Tipo de Movimento',
                                      style: TextStyles.listLabel,
                                    ),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '${controller.orderType.value} - ${controller.orderType.label}',
                                            style: TextStyles.listContentLarge,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Visibility(
                                  visible: controller.canEdit && controller.orderType.value != 'B',
                                  child: IconButton(
                                    visualDensity: VisualDensity.compact,
                                    color: AppColors.caribbeanGreen,
                                    icon: Icon(Icons.change_circle_outlined, size: 25.0),
                                    onPressed: () async {
                                      await controller.changeTypeOrder(context);
                                      setState(() {});
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                          //Tabela de preço
                          Visibility(
                            visible: false,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Tabela de Preço',
                                  style: TextStyles.listLabel,
                                ),
                                Text(
                                  '${controller.priceListLabel}',
                                  style: TextStyles.listContentLarge,
                                ),
                              ],
                            ),
                          ),
                              ],
                            ),
                            second: Row(
                            children: [
                              Expanded(
                                flex: 8,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Representante',
                                      style: TextStyles.listLabel,
                                    ),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '${controller.representativeLabel}',
                                            style: TextStyles.listContentLarge,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Visibility(
                                  visible: controller.canEdit,
                                  child: IconButton(
                                    visualDensity: VisualDensity.compact,
                                    color: AppColors.caribbeanGreen,
                                    icon: Icon(Icons.change_circle_outlined, size: 25.0),
                                    onPressed: () async {
                                      await controller.changeRepresentative(context);
                                      setState(() {});
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                          ),
                          //Condição de pagamento
                          Visibility(
                            visible: controller.orderType.value != 'B',
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 8,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Condição de Pagamento',
                                        style: TextStyles.listLabel,
                                      ),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              '${controller.paymentTermLabel}',
                                              style: TextStyles.listContentLarge,
                                            ),
                                          ),
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Visibility(
                                    visible: controller.canEdit,
                                    child: IconButton(
                                      visualDensity: VisualDensity.compact,
                                      color: AppColors.caribbeanGreen,
                                      icon: Icon(Icons.change_circle_outlined, size: 25.0),
                                      onPressed: () async {
                                        await controller.changePaymentTerm(context);
                                        setState(() {});
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          //Observação (somente após enviado, para conferência)
                          Visibility(
                            visible: !controller.canEdit,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 8),
                                Text(
                                  'Observação Pedido',
                                  style: TextStyles.listLabel,
                                ),
                                Text(
                                  controller.noteLabel,
                                  style: TextStyles.listContentLarge,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Observação Nota Fiscal',
                                  style: TextStyles.listLabel,
                                ),
                                Text(
                                  controller.noteInvoiceLabel,
                                  style: TextStyles.listContentLarge,
                                ),
                                SizedBox(height: 8),
                              ],
                            ),
                          ),
                          //Desconto
                          Visibility(
                            visible: controller.applyPaymentTermDiscount,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: controller.discountPercentageController,
                                    textAlign: TextAlign.end,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      CurrencyTextInputFormatter.currency(
                                        locale: 'pt_BR',
                                        name: '',
                                        decimalDigits: 2,
                                      )
                                    ],
                                    decoration: InputDecoration(
                                      label: Text('Desc. cond. pagto (%)'),
                                      enabled: controller.canEdit,
                                      filled: !controller.canEdit,
                                      isDense: true,
                                      floatingLabelBehavior: FloatingLabelBehavior.always,
                                    ),
                                    onFieldSubmitted: (value) {
                                      controller.discountPercentageChanged(context, value);
                                      setState(() {});
                                    },
                                    onChanged: (value) {
                                      if (value.isEmpty) controller.discountPercentageController.text = '0';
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
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 0),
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
                    padding: EdgeInsets.only(
                      top: 4,
                      bottom: 8 + (controller.canEdit ? 0.0 : MediaQuery.viewPaddingOf(context).bottom),
                      left: 8,
                      right: 8,
                    ),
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
                ],
              );
            } else {
              return Center(
                child: isIOS ? CupertinoActivityIndicator() : CircularProgressIndicator(),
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
        bottomNavigationBar: controller.canEdit
            ? SafeArea(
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
                      labelPrimary: "❌ Cancelar",
                      onTapPrimary: () => controller.cancel(context),
                      labelSecondary: "✅ Finalizar",
                      onTapSecondary: () async => await controller.finish(context),
                    ),
                  ],
                ),
              )
            : null,
      ),
    );
  }
}
