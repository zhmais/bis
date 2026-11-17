import 'package:bis/apis/app/bis_http.dart';
import 'package:bis/shared/utils/platform_info.dart';

import 'package:bis/shared/layout/desktop_layout.dart';
import 'package:bis/modules/order_register/order_item/order_item_controller.dart';
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
import 'package:bis/shared/widgets/numeric_text_form_field/numeric_text_form_field.dart';
import 'package:bis/shared/widgets/product_stock_list_tile/product_stock_list_tile.dart';
import 'package:bis/shared/widgets/set_buttons/set_label_buttons.dart';
import 'package:bis/shared/widgets/app_scaffold/app_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../shared/widgets/keyboard_overlay/keyboard_overlay.dart';

class OrderItemPage extends StatefulWidget {
  final Map<String, dynamic> arguments;
  const OrderItemPage({Key? key, required this.arguments}) : super(key: key);

  @override
  _OrderItemPageState createState() => _OrderItemPageState();
}

class _OrderItemPageState extends State<OrderItemPage> {
  late OrderItemController controller;

  final estoqueFocusNode = FocusNode();
  final quantFocusNode = FocusNode();
  final precoTabelaFocusNode = FocusNode();
  final precoVendaFocusNode = FocusNode();
  final descontoFocusNode = FocusNode();
  final percDescontoFocusNode = FocusNode();

  @override
  void initState() {
    controller = OrderItemController(widget.arguments);
    controller.updateTotal();

    estoqueFocusNode.addListener(() {
      if (estoqueFocusNode.hasFocus) {
        if (isIOS) KeyboardOverlay.showOverlay(context);
      } else {
        if (isIOS) KeyboardOverlay.removeOverlay();
      }
    });

    quantFocusNode.addListener(() {
      if (quantFocusNode.hasFocus) {
        if (isIOS) KeyboardOverlay.showOverlay(context);
      } else {
        if (isIOS) KeyboardOverlay.removeOverlay();
        setState(() {
          controller.quantityChanged(controller.quantityController.text);
        });
      }
    });

    precoTabelaFocusNode.addListener(() {
      if (precoTabelaFocusNode.hasFocus) {
        if (isIOS) KeyboardOverlay.showOverlay(context);
      } else {
        if (isIOS) KeyboardOverlay.removeOverlay();
      }
    });

    precoVendaFocusNode.addListener(() {
      if (precoVendaFocusNode.hasFocus) {
        if (isIOS) KeyboardOverlay.showOverlay(context);
      } else {
        if (isIOS) KeyboardOverlay.removeOverlay();
        setState(() {
          controller.salePriceChanged(context, controller.salePriceController.text);
        });
      }
    });

    descontoFocusNode.addListener(() {
      if (descontoFocusNode.hasFocus) {
        if (isIOS) KeyboardOverlay.showOverlay(context);
      } else {
        if (isIOS) KeyboardOverlay.removeOverlay();
        setState(() {
          controller.discountPercentageChanged(context, controller.discountPercentageController.text);
        });
      }
    });

    percDescontoFocusNode.addListener(() {
      if (percDescontoFocusNode.hasFocus) {
        if (isIOS) KeyboardOverlay.showOverlay(context);
      } else {
        if (isIOS) KeyboardOverlay.removeOverlay();
        setState(() {
          controller.discountValueChanged(context, controller.discountValueController.text);
        });
      }
    });

    super.initState();
  }

  @override
  void dispose() {
    estoqueFocusNode.dispose();
    quantFocusNode.dispose();
    precoTabelaFocusNode.dispose();
    precoVendaFocusNode.dispose();
    descontoFocusNode.dispose();
    percDescontoFocusNode.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: AppColors.background,
      appBar: AppBarWidget(
        title: 'Item do Pedido',
        showBackButton: DesktopMetrics.active,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: controller.formKey,
            child: SingleChildScrollView(
              child: DesktopScrollForm(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      '${controller.productId} - ${controller.name}',
                      style: GoogleFonts.montserrat(fontSize: 16, color: AppColors.caribbeanGreen),
                    ),
                  ),
                  Text(controller.barCode),
                  SizedBox(height: 26),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: NumericTextFormField(
                          controller: controller.stockController,
                          labelText: 'Estoque',
                          focusNode: estoqueFocusNode,
                          decimals: Settings.instance.quantityDecimals,
                          enabled: false,
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: NumericTextFormField(
                          controller: controller.quantityController,
                          labelText: 'Quantidade',
                          focusNode: quantFocusNode,
                          decimals: Settings.instance.quantityDecimals,
                          validator: (value) => controller.quantityValidator(value),
                          onFieldSubmitted: (value) {
                            setState(() {
                              controller.quantityChanged(value);
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.stroke,
                  ),
                  SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: NumericTextFormField(
                          controller: controller.tagPriceController,
                          focusNode: precoTabelaFocusNode,
                          labelText: 'Preço de Tabela',
                          decimals: Settings.instance.currencyDecimals,
                          enabled: false,
                          prefixText: 'R\$',
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: NumericTextFormField(
                          controller: controller.salePriceController,
                          focusNode: precoVendaFocusNode,
                          enabled: controller.isDiscountAllowed,
                          labelText: 'Preço de Venda',
                          decimals: Settings.instance.currencyDecimals,
                          prefixText: 'R\$',
                          validator: (value) => controller.salePriceValidator(value),
                          onFieldSubmitted: (value) {
                            setState(() {
                              controller.salePriceChanged(context, value);
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: NumericTextFormField(
                          controller: controller.discountPercentageController,
                          enabled: controller.isDiscountAllowed,
                          focusNode: descontoFocusNode,
                          labelText: 'Desconto (%)',
                          decimals: 2,
                          validator: (value) => controller.discountPercentageValidator(value),
                          onFieldSubmitted: (value) {
                            setState(() {
                              controller.discountPercentageChanged(context, value);
                            });
                          },
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: NumericTextFormField(
                          controller: controller.discountValueController,
                          enabled: controller.isDiscountAllowed,
                          focusNode: percDescontoFocusNode,
                          labelText: 'Desconto (R\$)',
                          decimals: Settings.instance.currencyDecimals,
                          validator: (value) => controller.discountValueValidator(value),
                          onFieldSubmitted: (value) {
                            setState(() {
                              controller.discountValueChanged(context, value);
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 32),
                  Stack(children: [
                    Align(
                      alignment: Alignment.bottomLeft,
                      child: Text(
                        'Total',
                        style: TextStyles.inputTitleLarge,
                      ),
                    ),
                    Align(
                      alignment: Alignment.bottomRight,
                      child: Text(
                        '${Utils.currencyFormatTwoDigit(controller.total, showSymbol: true)}',
                        style: TextStyles.inputTitleLarge,
                      ),
                    ),
                  ]),
                  Divider(
                    height: 2,
                    thickness: 2,
                    color: AppColors.stroke,
                  ),
                  FutureBuilder(
                    future: controller.query(controller.productId),
                    builder: (_, snapshot) {
                      if (snapshot.connectionState == ConnectionState.done) {
                        return controller.productStock.isNotEmpty
                            ? ListView.separated(
                                itemCount: controller.productStock.length,
                                separatorBuilder: (_, __) => Divider(),
                                primary: false,
                                shrinkWrap: true,
                                itemBuilder: (_, index) {
                                  final e = controller.productStock[index];
                                  return ProductStockListTile(
                                    stock: e,
                                  );
                                },
                              )
                            : Center();
                      } else {
                        return Center();
                      }
                    },
                  ),
                  controller.urlImage1 != ''
                      ? Padding(
                          padding: const EdgeInsets.all(40.0),
                          child: Center(
                            child: InkWell(
                              onTap: () => Navigator.pushNamed(context, '/product_photo', arguments: controller.urlImage1),
                              child: Image.network(
                                BisHttp.resolveMediaUrl(controller.urlImage1),
                                errorBuilder: (context, exception, stackTrace) {
                                  return Text('Imagem não encontrada');
                                },
                              ),
                            ),
                          ),
                        )
                      : Container(),
                ],
              ),
              ),
            ),
          ),
        ),
      ),
      bottomSheet: Container(
        color: AppMaterialColors.paoloVeroneseGreen[50],
        padding: EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Total do pedido', style: TextStyles.inputTitle),
            Text(
                Utils.currencyFormatTwoDigit(
                  controller.totalOrder,
                  showSymbol: true,
                ),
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
              labelPrimary: "❌Cancelar",
              onTapPrimary: () => Navigator.pop(context),
              labelSecondary: "✅ Confirmar",
              onTapSecondary: () => controller.confirmItem(context),
            ),
          ],
        ),
      ),
    );
  }
}
