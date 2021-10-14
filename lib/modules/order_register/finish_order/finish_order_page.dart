import 'dart:io';

import 'package:bis/modules/order_register/finish_order/finish_order_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
import 'package:bis/shared/widgets/set_buttons/set_label_buttons.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class FinishOrderPage extends StatefulWidget {
  final int orderId;
  const FinishOrderPage({Key? key, required this.orderId}) : super(key: key);

  @override
  _FinishOrderPageState createState() => _FinishOrderPageState();
}

class _FinishOrderPageState extends State<FinishOrderPage> {
  final controller = FinishOrderController();

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        controller.onWillPop();
        return true;
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBarWidget(title: 'Pedido'),
        body: FutureBuilder(
          future: controller.init(widget.orderId),
          builder: (_, snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Form(
                  key: controller.formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: TextEditingController()
                            ..text = controller.companyUnit.fantasyName,
                          enabled: false,
                          minLines: 1,
                          maxLines: 2,
                          style: TextStyles.input,
                          decoration: InputDecoration(
                            labelText: 'Unidade',
                            isDense: true,
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            border: InputBorder.none,
                          ),
                        ),
                        TextField(
                          controller: TextEditingController()
                            ..text = controller.customer.fantasyName,
                          enabled: false,
                          minLines: 1,
                          maxLines: 2,
                          style: TextStyles.input,
                          decoration: InputDecoration(
                            labelText: 'Cliente',
                            isDense: true,
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            border: InputBorder.none,
                          ),
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: TextField(
                                controller: TextEditingController()
                                  ..text = controller.priceList.name,
                                enabled: false,
                                minLines: 1,
                                maxLines: 3,
                                style: TextStyles.input,
                                decoration: InputDecoration(
                                  labelText: 'Tabela de Preço',
                                  isDense: true,
                                  floatingLabelBehavior:
                                      FloatingLabelBehavior.always,
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                            Expanded(
                              child: TextField(
                                controller: TextEditingController()
                                  ..text = controller.paymentTerm.name,
                                enabled: false,
                                minLines: 1,
                                maxLines: 3,
                                style: TextStyles.input,
                                decoration: InputDecoration(
                                  labelText: 'Condição de Pagamento',
                                  isDense: true,
                                  floatingLabelBehavior:
                                      FloatingLabelBehavior.always,
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                          ],
                        ),
                        TextFormField(
                          controller: controller.noteController,
                          textInputAction: TextInputAction.done,
                          minLines: 1,
                          maxLines: 5,
                          style: TextStyles.input,
                          decoration: InputDecoration(
                            labelText: 'Observação',
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) => controller.noteValidator(value),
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
                enablePrimaryColor: true,
                labelPrimary: "Salvar e Enviar",
                onTapPrimary: () => controller.saveAndSend(context),
                showSecondary: false,
                labelSecondary: "",
                onTapSecondary: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}
