import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/widgets/order_item_dialog/order_item_dialog_controller.dart';
import 'package:currency_text_input_formatter/currency_text_input_formatter.dart';
import 'package:flutter/material.dart';

class OrderItemDialog extends StatefulWidget {
  final String name;
  final double stock;
  final double tagPrice;
  final int? quantity;
  final double? salePrice;
  final double? discountPercentage;
  final double? discountValue;
  const OrderItemDialog(
      {Key? key,
      required this.name,
      required this.stock,
      required this.tagPrice,
      this.quantity,
      this.salePrice,
      this.discountPercentage,
      this.discountValue})
      : super(key: key);

  @override
  _OrderItemDialogState createState() => _OrderItemDialogState();
}

class _OrderItemDialogState extends State<OrderItemDialog> {
  final quantityFocusNode = FocusNode();
  final salePriceFocusNode = FocusNode();
  final discountPercentageFocusNode = FocusNode();
  final discountValueFocusNode = FocusNode();

  late OrderItemDialogController controller;

  @override
  void initState() {
    controller = OrderItemDialogController(
      widget.name,
      widget.stock,
      widget.tagPrice,
      widget.quantity,
      widget.salePrice,
      widget.discountPercentage,
      widget.discountValue,
    );
    controller.updateTotal();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
              bottomLeft: Radius.circular(4),
              bottomRight: Radius.circular(4))),
      titlePadding: EdgeInsets.all(0),
      title: Container(
          decoration: BoxDecoration(
              color: AppColors.paoloVeroneseGreen,
              borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16), topRight: Radius.circular(16))),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
            child: Text(
              controller.name,
              style: TextStyles.dialogTitleBackgroundDense,
            ),
          )),
      content: SingleChildScrollView(
        child: Container(
          width: MediaQuery.of(context).size.width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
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
                      focusNode: quantityFocusNode,
                      style: TextStyles.input,
                      decoration: InputDecoration(
                          labelText: 'Quantidade',
                          floatingLabelBehavior: FloatingLabelBehavior.always,
                          border: OutlineInputBorder()),
                      onFieldSubmitted: (value) {
                        controller.quantityChanged(int.parse(value));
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
              TextField(
                controller: controller.tagPriceController,
                style: TextStyles.input,
                textAlign: TextAlign.end,
                enabled: false,
                decoration: InputDecoration(
                    labelText: 'Preço de Tabela',
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                    prefixText: 'R\$',
                    border: OutlineInputBorder(),
                    filled: true),
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: controller.salePriceController,
                focusNode: salePriceFocusNode,
                style: TextStyles.input,
                textAlign: TextAlign.end,
                inputFormatters: [
                  CurrencyTextInputFormatter(
                      locale: 'pt_BR', name: '', decimalDigits: 4)
                ],
                decoration: InputDecoration(
                    labelText: 'Preço de Venda',
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                    prefixText: 'R\$',
                    border: OutlineInputBorder()),
                onFieldSubmitted: (value) {
                  controller.salePriceChanged(value);
                  setState(() {});
                },
              ),
              SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: controller.discountPercentageController,
                      focusNode: discountPercentageFocusNode,
                      style: TextStyles.input,
                      textAlign: TextAlign.end,
                      inputFormatters: [
                        CurrencyTextInputFormatter(
                            locale: 'pt_BR', name: '', decimalDigits: 2)
                      ],
                      decoration: InputDecoration(
                          labelText: 'Desconto (%)',
                          floatingLabelBehavior: FloatingLabelBehavior.always,
                          border: OutlineInputBorder()),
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
                      focusNode: discountValueFocusNode,
                      style: TextStyles.input,
                      textAlign: TextAlign.end,
                      inputFormatters: [
                        CurrencyTextInputFormatter(
                            locale: 'pt_BR', name: '', decimalDigits: 4)
                      ],
                      decoration: InputDecoration(
                          labelText: 'Desconto (R\$)',
                          floatingLabelBehavior: FloatingLabelBehavior.always,
                          border: OutlineInputBorder()),
                      onFieldSubmitted: (value) {
                        controller.discountValueChanged(value);
                        setState(() {});
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              Align(
                alignment: Alignment.bottomRight,
                child: Text(
                  'R\$ ${controller.formatTwoDigit(controller.total)}',
                  style: TextStyles.inputTitleLarge,
                ),
              ),
              Divider(
                height: 2,
                thickness: 2,
                color: AppColors.stroke,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context), child: Text('Cancelar')),
        TextButton(onPressed: () {}, child: Text('Adicionar'))
      ],
    );
  }
}
