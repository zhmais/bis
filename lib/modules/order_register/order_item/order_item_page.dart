import 'dart:io';

import 'package:bis/modules/order_register/order_item/order_item_controller.dart';
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
import 'package:bis/shared/widgets/numeric_text_form_field/numeric_text_form_field.dart';
import 'package:bis/shared/widgets/set_buttons/set_label_buttons.dart';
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

  final numberFocusNode = FocusNode();

  @override
  void initState() {
    if (Platform.isIOS) {
      numberFocusNode.addListener(() {
        if (numberFocusNode.hasFocus) {
          KeyboardOverlay.showOverlay(context);
        } else {
          KeyboardOverlay.removeOverlay();
        }
      });
    }

    controller = OrderItemController(widget.arguments);
    controller.updateTotal();
    super.initState();
  }

  @override
  void dispose() {
    numberFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBarWidget(
        title: 'Item do Pedido',
        showBackButton: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: controller.formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 26),
                    child: Text(
                      '${controller.productId} - ${controller.name}',
                      style: GoogleFonts.montserrat(fontSize: 16, color: AppColors.caribbeanGreen),
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: NumericTextFormField(
                          controller: controller.stockController,
                          labelText: 'Estoque',
                          focusNode: numberFocusNode,
                          decimals: Settings.instance.quantityDecimals,
                          enabled: false,
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: NumericTextFormField(
                          controller: controller.quantityController,
                          labelText: 'Quantidade',
                          focusNode: numberFocusNode,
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
                          focusNode: numberFocusNode,
                          labelText: 'Preço de Tabela',
                          decimals: 4,
                          enabled: false,
                          prefixText: 'R\$',
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: NumericTextFormField(
                          controller: controller.salePriceController,
                          focusNode: numberFocusNode,
                          enabled: controller.isDiscountAllowed,
                          labelText: 'Preço de Venda',
                          decimals: 4,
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
                          focusNode: numberFocusNode,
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
                          focusNode: numberFocusNode,
                          labelText: 'Desconto (R\$)',
                          decimals: 2,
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
                  controller.urlImage1 != ''
                      ? Padding(
                          padding: const EdgeInsets.all(40.0),
                          child: InkWell(
                            onTap: () => Navigator.pushNamed(context, '/product_photo', arguments: controller.urlImage1),
                            child: Center(child: Image.network(controller.urlImage1)),
                          ),
                        )
                      : Container(),
                ],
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
