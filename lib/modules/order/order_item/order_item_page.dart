import 'package:bis/modules/order/order_item/order_item_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:bis/shared/widgets/numeric_text_form_field/numeric_text_form_field.dart';
import 'package:bis/shared/widgets/set_buttons/set_label_buttons.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class OrderItemPage extends StatefulWidget {
  final Map<String, dynamic> arguments;
  const OrderItemPage({Key? key, required this.arguments}) : super(key: key);

  @override
  _OrderItemPageState createState() => _OrderItemPageState();
}

class _OrderItemPageState extends State<OrderItemPage> {
  late OrderItemController controller;

  @override
  void initState() {
    controller = OrderItemController(widget.arguments);
    controller.updateTotal();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text('Item do Pedido'),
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
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: NumericTextFormField(
                          controller: controller.stockController,
                          labelText: 'Estoque',
                          decimals: 3,
                          enabled: false,
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: NumericTextFormField(
                          controller: controller.quantityController,
                          labelText: 'Quantidade',
                          decimals: 3,
                          validator: (value) =>
                              controller.quantityValidator(value),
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
                          labelText: 'Preço de Venda',
                          decimals: 4,
                          prefixText: 'R\$',
                          validator: (value) =>
                              controller.salePriceValidator(value),
                          onFieldSubmitted: (value) {
                            setState(() {
                              controller.salePriceChanged(value);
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
                          labelText: 'Desconto (%)',
                          decimals: 2,
                          validator: (value) =>
                              controller.discountPercentageValidator(value),
                          onFieldSubmitted: (value) {
                            setState(() {
                              controller.discountPercentageChanged(value);
                            });
                          },
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: NumericTextFormField(
                          controller: controller.discountValueController,
                          labelText: 'Desconto (R\$)',
                          decimals: 2,
                          validator: (value) =>
                              controller.discountValueValidator(value),
                          onFieldSubmitted: (value) {
                            setState(() {
                              controller.discountValueChanged(value);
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
              labelPrimary: "Cancelar",
              onTapPrimary: () => Navigator.pop(context),
              labelSecondary: "Confirmar",
              onTapSecondary: () => controller.confirmItem(context),
            ),
          ],
        ),
      ),
    );
  }
}
