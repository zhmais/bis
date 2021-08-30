import 'package:bis/modules/order/order_item/order_item_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:bis/shared/widgets/set_buttons/set_label_buttons.dart';
import 'package:currency_text_input_formatter/currency_text_input_formatter.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class OrderItemPage extends StatefulWidget {
  final Map<String, dynamic> arguments;
  // final String name;
  // final double stock;
  // final double tagPrice;
  // final int? quantity;
  // final double? salePrice;
  // final double? discountPercentage;
  // final double? discountValue;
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
                        child: TextField(
                          controller: controller.stockController,
                          style: TextStyles.input,
                          enabled: false,
                          decoration: InputDecoration(
                              labelText: 'Estoque',
                              border: OutlineInputBorder(),
                              filled: true),
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: controller.quantityController,
                          style: TextStyles.input,
                          decoration: InputDecoration(
                              labelText: 'Quantidade',
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                              border: OutlineInputBorder()),
                          validator: (value) =>
                              controller.quantityValidator(value),
                          onFieldSubmitted: (value) {
                            controller.quantityChanged(value);
                            setState(() {});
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
                        child: TextField(
                          controller: controller.tagPriceController,
                          style: TextStyles.input,
                          textAlign: TextAlign.end,
                          enabled: false,
                          decoration: InputDecoration(
                              labelText: 'Preço de Tabela',
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                              prefixText: 'R\$',
                              border: OutlineInputBorder(),
                              filled: true),
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: controller.salePriceController,
                          style: TextStyles.input,
                          textAlign: TextAlign.end,
                          inputFormatters: [
                            CurrencyTextInputFormatter(
                                locale: 'pt_BR', name: '', decimalDigits: 4)
                          ],
                          decoration: InputDecoration(
                              labelText: 'Preço de Venda',
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                              prefixText: 'R\$',
                              border: OutlineInputBorder()),
                          validator: (value) =>
                              controller.salePriceValidator(value),
                          onFieldSubmitted: (value) {
                            controller.salePriceChanged(value);
                            setState(() {});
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
                        child: TextFormField(
                          controller: controller.discountPercentageController,
                          style: TextStyles.input,
                          textAlign: TextAlign.end,
                          inputFormatters: [
                            CurrencyTextInputFormatter(
                                locale: 'pt_BR', name: '', decimalDigits: 2)
                          ],
                          decoration: InputDecoration(
                              labelText: 'Desconto (%)',
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                              border: OutlineInputBorder()),
                          validator: (value) =>
                              controller.discountPercentageValidator(value),
                          onFieldSubmitted: (value) {
                            controller.discountPercentageChanged(value);
                            setState(() {});
                          },
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: controller.discountValueController,
                          style: TextStyles.input,
                          textAlign: TextAlign.end,
                          inputFormatters: [
                            CurrencyTextInputFormatter(
                                locale: 'pt_BR', name: '', decimalDigits: 4)
                          ],
                          decoration: InputDecoration(
                              labelText: 'Desconto (R\$)',
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                              border: OutlineInputBorder()),
                          validator: (value) =>
                              controller.discountValueValidator(value),
                          onFieldSubmitted: (value) {
                            controller.discountValueChanged(value);
                            setState(() {});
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
                        'R\$ ${Utils.currencyFormatTwoDigit(controller.total)}',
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
