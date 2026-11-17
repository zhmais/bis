import 'package:universal_io/io.dart';
import 'package:bis/shared/utils/platform_info.dart';

import 'package:bis/shared/layout/desktop_layout.dart';
import 'package:bis/modules/order_register/finish_order/finish_order_arguments.dart';
import 'package:bis/modules/order_register/finish_order/finish_order_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
import 'package:bis/shared/widgets/local_image/local_image.dart';
import 'package:flutter/foundation.dart';
import 'package:bis/shared/widgets/numeric_text_form_field/numeric_text_form_field.dart';
import 'package:bis/shared/widgets/set_buttons/set_label_buttons.dart';
import 'package:currency_text_input_formatter/currency_text_input_formatter.dart';
import 'package:flutter/cupertino.dart';
import 'package:bis/shared/widgets/app_scaffold/app_scaffold.dart';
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
  final customerIdFocus = FocusNode();

  @override
  void initState() {
    if (isIOS) {
      numberFocusNode.addListener(() {
        if (numberFocusNode.hasFocus) {
          KeyboardOverlay.showOverlay(context);
        } else {
          KeyboardOverlay.removeOverlay();
        }
      });

      customerIdFocus.addListener(() {
        if (customerIdFocus.hasFocus) {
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
    controller.noteFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        await controller.onWillPop();
        if (!mounted) return;
        Navigator.of(context).pop();
      },
      child: AppScaffold(
        backgroundColor: AppColors.background,

        //App bar
        appBar: AppBarWidget(title: 'Pedido', onWillPop: true),

        //Corpo
        body: FutureBuilder(
          future: controller.init(widget.arguments.orderId),
          builder: (_, snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Form(
                  key: controller.formKey,
                  child: SingleChildScrollView(
                    child: DesktopScrollForm(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        //Unidade
                        TextField(
                          controller: TextEditingController()..text = '${controller.companyUnit.id} - ${controller.companyUnit.fantasyName}',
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

                        const SizedBox(height: DesktopMetrics.floatingLabelGap),
                        //Cliente
                        TextField(
                          controller: TextEditingController()..text = '${controller.customer.customerId} - ${controller.customer.displayName}',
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

                        const SizedBox(height: DesktopMetrics.floatingLabelGap),
                        //Tipo de pedido
                        TextField(
                          controller: TextEditingController()..text = '${controller.orderType.value} - ${controller.orderType.label}',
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

                        const SizedBox(height: DesktopMetrics.floatingLabelGap),
                        //Tabela de preço
                        TextField(
                          controller: TextEditingController()..text = '${controller.priceList.code} - ${controller.priceList.name}',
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

                        //Condição de pagamento
                        Visibility(
                          visible: controller.orderType.value != 'B',
                          child: Padding(
                            padding: const EdgeInsets.only(
                              top: DesktopMetrics.floatingLabelGap,
                            ),
                            child: TextField(
                              controller: TextEditingController()..text = '${controller.paymentTerm.paymentTermId} - ${controller.paymentTerm.name}',
                              enabled: false,
                              minLines: 1,
                              maxLines: 2,
                              style: TextStyles.listTitle,
                              decoration: InputDecoration(
                                labelText: 'Condição de Pagamento',
                                isDense: true,
                                floatingLabelBehavior: FloatingLabelBehavior.always,
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                        ),

                        //Desconto
                        Visibility(
                          visible: controller.applyPaymentTermDiscount && controller.orderType.value != 'B',
                          child: Padding(
                            padding: const EdgeInsets.only(
                              top: DesktopMetrics.floatingLabelGap,
                            ),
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
                                        decimalDigits: 1,
                                      )
                                    ],
                                    decoration: InputDecoration(
                                      label: Text('Desconto (%)'),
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
                        ),

                        //Pedido cliente
                        const SizedBox(height: DesktopMetrics.floatingLabelGap),
                        NumericTextFormField(
                          focusNode: customerIdFocus,
                          controller: controller.customerOrderIdController,
                          labelText: 'Número pedido cliente',
                          textAlign: TextAlign.left,
                          decimals: 0,
                          enabled: true,
                        ),

                        //Observação pedido
                        const SizedBox(height: DesktopMetrics.floatingLabelGap),
                        TextFormField(
                          key: controller.noteFieldKey,
                          focusNode: controller.noteFocusNode,
                          controller: controller.noteController,
                          textInputAction: TextInputAction.done,
                          minLines: 4,
                          maxLines: 4,
                          style: TextStyles.input,
                          decoration: InputDecoration(
                            labelText: 'Observação Pedido',
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) => controller.noteValidator(value),
                          onChanged: (value) => controller.saveAndSend(context, false, false),
                        ),

                        //Observação nota fiscal
                        const SizedBox(height: DesktopMetrics.floatingLabelGap),
                        TextFormField(
                          controller: controller.noteInvoiceController,
                          textInputAction: TextInputAction.done,
                          minLines: 4,
                          maxLines: 4,
                          style: TextStyles.input,
                          decoration: InputDecoration(
                            labelText: 'Observação Nota Fiscal',
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (value) => controller.saveAndSend(context, false, false),
                        ),

                        //Photo 1
                        SizedBox(height: 8),
                        Divider(),
                        controller.hasPhoto01
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: GestureDetector(
                                  onTap: () async => {
                                    if (await controller.alertConfirm(context) == true)
                                      {
                                        if (!kIsWeb) File(controller.photoPath01!).delete(),
                                        controller.photoPath01 = "",
                                        controller.saveAndSend(context, false, false),
                                        setState(() {}),
                                      }
                                  },
                                  child: LocalImage(
                                    path: controller.photoPath01!,
                                    height: DesktopMetrics.active ? 240 : null,
                                    fit: DesktopMetrics.active ? BoxFit.contain : null,
                                  ),
                                ),
                              )
                            : Container(),

                        //Photo 2
                        SizedBox(height: 8),
                        controller.hasPhoto02
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: GestureDetector(
                                  onTap: () async => {
                                    if (await controller.alertConfirm(context) == true)
                                      {
                                        if (!kIsWeb) File(controller.photoPath02!).delete(),
                                        controller.photoPath02 = "",
                                        controller.saveAndSend(context, false, false),
                                        setState(() {}),
                                      }
                                  },
                                  child: LocalImage(
                                    path: controller.photoPath02!,
                                    height: DesktopMetrics.active ? 240 : null,
                                    fit: DesktopMetrics.active ? BoxFit.contain : null,
                                  ),
                                ),
                              )
                            : Container(),
                      ],
                    ),
                    ),
                  ),
                ),
              );
            } else {
              return Center(
                child: isIOS ? CupertinoActivityIndicator() : CircularProgressIndicator(),
              );
            }
          },
        ),

        //Barra botões inferiores
        bottomNavigationBar: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              //Totalizadores
              FutureBuilder(
                future: controller.init(widget.arguments.orderId),
                builder: (_, snapshot) {
                  if (snapshot.connectionState == ConnectionState.done) {
                    return Container(
                      color: AppMaterialColors.paoloVeroneseGreen[50],
                      padding: EdgeInsets.all(16),
                      child: Container(
                        child: Row(
                          children: [
                            //Total Tabela
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [Text('Total Tabela', style: TextStyle(fontSize: 12, color: AppColors.heading)), Text(Utils.currencyFormatTwoDigit(controller.totalTagPrice), style: TextStyles.inputTitle)],
                            ),

                            //Total Desconto
                            Expanded(
                              child: Center(
                                heightFactor: 0,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [Text('Total Desconto', style: TextStyle(fontSize: 12, color: AppColors.heading)), Text(Utils.currencyFormatTwoDigit(controller.totalDiscount), style: TextStyles.inputTitle)],
                                ),
                              ),
                            ),

                            //Total Liquido
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [Text('Total Liquido', style: TextStyle(fontSize: 12, color: AppColors.heading)), Text(Utils.currencyFormatTwoDigit(controller.total), style: TextStyles.inputTitle)],
                            ),
                          ],
                        ),
                      ),
                    );
                  } else {
                    return Center();
                  }
                },
              ),

              //Divisão
              Divider(
                height: 1,
                thickness: 1,
                color: AppColors.stroke,
              ),

              //Rascunho
              Visibility(
                visible: widget.arguments.orderType != 'O',
                child: SetLabelButtons(
                  enableSecondaryColor: true,
                  labelPrimary: "📝 Rascunho",
                  onTapPrimary: () => controller.saveAndSend(context, false, true),
                  labelSecondary: "✅ Salvar e Enviar",
                  onTapSecondary: () => controller.saveAndSend(context, true, true),
                ),
              ),

              //Salvar
              Visibility(
                visible: widget.arguments.orderType == 'O',
                child: SetLabelButtons(
                  showSecondary: false,
                  enablePrimaryColor: true,
                  labelPrimary: "✅ Salvar",
                  onTapPrimary: () => controller.saveAndSend(context, true, true),
                  labelSecondary: '',
                  onTapSecondary: () => {},
                ),
              ),
            ],
          ),
        ),

        //Botão para add photo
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
