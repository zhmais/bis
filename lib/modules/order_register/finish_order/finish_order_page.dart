import 'dart:io';

import 'package:bis/modules/order_register/finish_order/finish_order_arguments.dart';
import 'package:bis/modules/order_register/finish_order/finish_order_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
import 'package:bis/shared/widgets/set_buttons/set_label_buttons.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../shared/widgets/keyboard_overlay/keyboard_overlay.dart';

class FinishOrderPage extends StatefulWidget {
  final FinishArguments arguments;
  const FinishOrderPage({Key? key, required this.arguments}) : super(key: key);

  @override
  _FinishOrderPageState createState() => _FinishOrderPageState();
}

class _FinishOrderPageState extends State<FinishOrderPage> {
  final controller = FinishOrderController();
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
    super.initState();
  }

  @override
  void dispose() {
    numberFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return new WillPopScope(
      onWillPop: () async {
        await controller.onWillPop();
        return true;
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBarWidget(title: 'Pedido', onWillPop: true),
        body: FutureBuilder(
          future: controller.init(widget.arguments.orderId),
          builder: (_, snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Form(
                  key: controller.formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: TextEditingController()
                            ..text =
                                '${controller.companyUnit.id} - ${controller.companyUnit.fantasyName}',
                          enabled: false,
                          minLines: 1,
                          maxLines: 2,
                          style: TextStyles.listTitle,
                          decoration: InputDecoration(
                            labelText: 'Unidade',
                            isDense: true,
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            border: InputBorder.none,
                          ),
                        ),
                        TextField(
                          controller: TextEditingController()
                            ..text =
                                '${controller.customer.customerId} - ${controller.customer.fantasyName}',
                          enabled: false,
                          minLines: 1,
                          maxLines: 2,
                          style: TextStyles.listTitle,
                          decoration: InputDecoration(
                            labelText: 'Cliente',
                            isDense: true,
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            border: InputBorder.none,
                          ),
                        ),
                        TextField(
                          controller: TextEditingController()
                            ..text =
                                '${controller.orderType.value} - ${controller.orderType.label}',
                          enabled: false,
                          minLines: 1,
                          maxLines: 2,
                          style: TextStyles.listTitle,
                          decoration: InputDecoration(
                            labelText: 'Tipo de Movimento',
                            isDense: true,
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            border: InputBorder.none,
                          ),
                        ),
                        TextField(
                          controller: TextEditingController()
                            ..text =
                                '${controller.priceList.code} - ${controller.priceList.name}',
                          enabled: false,
                          minLines: 1,
                          maxLines: 2,
                          style: TextStyles.listTitle,
                          decoration: InputDecoration(
                            labelText: 'Tabela de Preço',
                            isDense: true,
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            border: InputBorder.none,
                          ),
                        ),
                        Visibility(
                          visible: controller.orderType.value != 'B',
                          child: TextField(
                            controller: TextEditingController()
                              ..text =
                                  '${controller.paymentTerm.paymentTermId} - ${controller.paymentTerm.name}',
                            enabled: false,
                            minLines: 1,
                            maxLines: 2,
                            style: TextStyles.listTitle,
                            decoration: InputDecoration(
                              labelText: 'Condição de Pagamento',
                              isDense: true,
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        SizedBox(height: 8),
                        TextFormField(
                          controller: controller.noteController,
                          textInputAction: TextInputAction.done,
                          minLines: 4,
                          maxLines: 4,
                          style: TextStyles.input,
                          decoration: InputDecoration(
                            labelText: 'Observação',
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) => controller.noteValidator(value),
                          onChanged: (value) =>
                              controller.saveAndSend(context, false, false),
                        ),
                        SizedBox(height: 8),
                        Container(
                          color: AppMaterialColors.paoloVeroneseGreen[50],
                          padding: EdgeInsets.all(16),
                          child: Container(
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
                                      Utils.currencyFormatTwoDigit(
                                          controller.totalTagPrice),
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
                                          'Total Desconto',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColors.heading,
                                          ),
                                        ),
                                        Text(
                                          Utils.currencyFormatTwoDigit(
                                              controller.totalDiscount),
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
                                      Utils.currencyFormatTwoDigit(
                                          controller.total),
                                      style: TextStyles.inputTitle,
                                    )
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        Divider(),
                        controller.hasPhoto01
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: GestureDetector(
                                  onTap: () async => {
                                    if (await controller
                                            .alertConfirm(context) ==
                                        true)
                                      {
                                        File(controller.photoPath01!).delete(),
                                        controller.photoPath01 = "",
                                        controller.saveAndSend(
                                            context, false, false),
                                        setState(() {}),
                                      }
                                  },
                                  child: Image.file(controller.photo01),
                                ),
                              )
                            : Container(),
                        SizedBox(height: 8),
                        controller.hasPhoto02
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: GestureDetector(
                                  onTap: () async => {
                                    if (await controller
                                            .alertConfirm(context) ==
                                        true)
                                      {
                                        File(controller.photoPath02!).delete(),
                                        controller.photoPath02 = "",
                                        controller.saveAndSend(
                                            context, false, false),
                                        setState(() {}),
                                      }
                                  },
                                  child: Image.file(controller.photo02),
                                ),
                              )
                            : Container(),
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
              Visibility(
                visible: widget.arguments.orderType != 'O',
                child: SetLabelButtons(
                  enableSecondaryColor: true,
                  labelPrimary: "📝 Rascunho",
                  onTapPrimary: () =>
                      controller.saveAndSend(context, false, true),
                  labelSecondary: "✅ Salvar e Enviar",
                  onTapSecondary: () =>
                      controller.saveAndSend(context, true, true),
                ),
              ),
              Visibility(
                visible: widget.arguments.orderType == 'O',
                child: SetLabelButtons(
                  showSecondary: false,
                  enablePrimaryColor: true,
                  labelPrimary: "✅ Salvar",
                  onTapPrimary: () =>
                      controller.saveAndSend(context, true, true),
                  labelSecondary: '',
                  onTapSecondary: () => {},
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          child: Icon(Icons.add_a_photo_outlined),
          onPressed: () async {
            await controller.takePhoto(context);
            await controller.saveAndSend(context, true, false);
            setState(() {});
          },
        ),
      ),
    );
  }
}
