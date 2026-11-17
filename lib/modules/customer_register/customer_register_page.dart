import 'package:universal_io/io.dart';
import 'package:bis/shared/utils/platform_info.dart';

import 'package:bis/shared/layout/desktop_layout.dart';
import 'package:bis/modules/customer_register/customer_register_controller.dart';
import 'package:bis/modules/customer_search/customer_search_arguments.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils/user_facing_error.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
import 'package:bis/shared/widgets/local_image/local_image.dart';
import 'package:flutter/foundation.dart';
import 'package:bis/shared/widgets/set_buttons/set_label_buttons.dart';
import 'package:brasil_fields/brasil_fields.dart';
import 'package:flutter/cupertino.dart';
import 'package:bis/shared/widgets/app_scaffold/app_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../shared/widgets/keyboard_overlay/keyboard_overlay.dart';

class CustomerRegisterPage extends StatefulWidget {
  final Customer? customer;
  const CustomerRegisterPage({Key? key, this.customer}) : super(key: key);

  @override
  _CustomerRegisterPageState createState() =>
      _CustomerRegisterPageState(customer);
}

class _CustomerRegisterPageState extends State<CustomerRegisterPage> {
  final Customer? customer;
  final controller = CustomerRegisterController();
  late final Future<bool> _initFuture;

  _CustomerRegisterPageState(this.customer);

  final cnpjFocusNode = FocusNode();
  final inscFocusnode = FocusNode();
  final cepFocusNode = FocusNode();
  final numberFocusNode = FocusNode();
  final phoneFocusNode = FocusNode();

  @override
  void initState() {
    _initFuture = controller.init(customer);
    if (isIOS) {
      cnpjFocusNode.addListener(() {
        if (cnpjFocusNode.hasFocus) {
          KeyboardOverlay.showOverlay(context);
        } else {
          KeyboardOverlay.removeOverlay();
          controller.getCustomer(controller.documentController.text);
          setState(() {});
        }
      });

      inscFocusnode.addListener(() {
        if (inscFocusnode.hasFocus) {
          KeyboardOverlay.showOverlay(context);
        } else {
          KeyboardOverlay.removeOverlay();
        }
      });

      cepFocusNode.addListener(() {
        if (cepFocusNode.hasFocus) {
          KeyboardOverlay.showOverlay(context);
        } else {
          KeyboardOverlay.removeOverlay();
        }
      });

      numberFocusNode.addListener(() {
        if (numberFocusNode.hasFocus) {
          KeyboardOverlay.showOverlay(context);
        } else {
          KeyboardOverlay.removeOverlay();
        }
      });

      phoneFocusNode.addListener(() {
        if (phoneFocusNode.hasFocus) {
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
    cnpjFocusNode.dispose();
    inscFocusnode.dispose();
    cepFocusNode.dispose();
    numberFocusNode.dispose();
    phoneFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        if (controller.canEdit) {
          await controller.cancel(context);
        } else {
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/search_customer',
            ModalRoute.withName('/home'),
            arguments: CustomerSearchArguments(onSelectPushToRoute: '/customer_register'),
          );
        }
      },
      child: AppScaffold(
        backgroundColor: AppColors.background,
        appBar: AppBarWidget(title: 'Cadastro de Cliente', onWillPop: true),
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
                        fallback: 'Não foi possível abrir este cliente. Tente novamente.',
                      ),
                      textAlign: TextAlign.center,
                      style: TextStyles.input,
                    ),
                  ),
                );
              }
              if (snapshot.hasData) {
                return SingleChildScrollView(
                  child: Form(
                    key: controller.formKey,
                    child: DesktopScrollForm(
                      maxWidth: 1080,
                      child: Container(
                      margin: EdgeInsets.all(18),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          DesktopFieldPair(
                            first: TextFormField(
                            controller: controller.socialNameController,
                            style: TextStyles.input,
                            keyboardType: TextInputType.text,
                            textInputAction: TextInputAction.next,
                            enabled: controller.canEdit,
                            textCapitalization: TextCapitalization.characters,
                            decoration: InputDecoration(
                              labelText: 'Razão social',
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                            ),
                            validator: (value) =>
                                controller.socialNameValidator(value),
                          ),
                            second: TextFormField(
                            controller: controller.fantasyNameController,
                            style: TextStyles.input,
                            keyboardType: TextInputType.text,
                            textInputAction: TextInputAction.next,
                            enabled: controller.canEdit,
                            textCapitalization: TextCapitalization.characters,
                            decoration: InputDecoration(
                              labelText: 'Nome fantasia',
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                            ),
                            validator: (value) =>
                                controller.fantasyNameValidator(value),
                          ),
                          ),
                          DesktopFieldPair(
                            first: TextFormField(
                            controller: controller.documentController,
                            style: TextStyles.input,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                            enabled: controller.canEdit,
                            focusNode: cnpjFocusNode,
                            decoration: InputDecoration(
                              labelText: 'CNPJ / CPF',
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              CpfOuCnpjFormatter()
                            ],
                            validator: (value) =>
                                controller.documentValidator(value),                            
                            onFieldSubmitted: (value) async {
                              await controller.getCustomer(value);
                              if (controller.addressNumberController.text == 'SN'){
                                controller.addressNoNumber = true;
                              }
                              setState(() {});
                            }
                          ),
                            second: TextFormField(
                            controller: controller.estateRegistrationController,
                            style: TextStyles.input,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                            enabled: controller.canEdit,
                            focusNode: inscFocusnode,
                            decoration: InputDecoration(
                              labelText: 'Inscrição Estadual',
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                          ),
                          ),
                          DesktopFieldPair(
                            first: TextFormField(
                            controller: controller.phoneNumberController,
                            style: TextStyles.input,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.next,
                            enabled: controller.canEdit,
                            focusNode: phoneFocusNode,
                            decoration: InputDecoration(
                              labelText: 'Telefone',
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              TelefoneInputFormatter()
                            ],
                            validator: (value) =>
                                controller.phoneNumberValidator(value),
                          ),
                            second: TextFormField(
                            controller: controller.emailAddressController,
                            style: TextStyles.input,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            enabled: controller.canEdit,
                            textCapitalization: TextCapitalization.none,
                            decoration: InputDecoration(
                              labelText: 'Email',
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                            ),
                          ),
                          ),
                          DesktopFieldPair(
                            first: TextFormField(
                            controller: controller.zipCodeController,
                            style: TextStyles.input,
                            keyboardType: TextInputType.number,
                            focusNode: cepFocusNode,
                            textInputAction: TextInputAction.next,
                            enabled: controller.canEdit,
                            decoration: InputDecoration(
                              labelText: 'CEP',
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              CepInputFormatter()
                            ],
                            validator: (value) => controller.zipCodeValidator(value),
                            onFieldSubmitted: (value) async{ 
                              controller.getCEP(value);
                            }
                          ),
                            second: TextFormField(
                            controller: controller.addressController,
                            style: TextStyles.input,
                            keyboardType: TextInputType.text,
                            textInputAction: TextInputAction.next,
                            enabled: controller.canEdit,
                            textCapitalization: TextCapitalization.characters,
                            decoration: InputDecoration(
                              labelText: 'Logradouro',
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                            ),
                            validator: (value) =>
                                controller.addressValidator(value),
                          ),
                          ),
                          DesktopFieldPair(
                            first: Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller:
                                      controller.addressNumberController,
                                  style: TextStyles.input,
                                  keyboardType: TextInputType.number,
                                  focusNode: numberFocusNode,
                                  textInputAction: TextInputAction.next,
                                  enabled: controller.canEdit &&
                                      !controller.addressNoNumber,
                                  textCapitalization:
                                      TextCapitalization.characters,
                                  decoration: InputDecoration(
                                    labelText: 'Número',
                                    floatingLabelBehavior:
                                        FloatingLabelBehavior.always,
                                  ),
                                  validator: (value) =>
                                      controller.addressNumberValidator(value),
                                ),
                              ),
                              Expanded(
                                child: CheckboxListTile(
                                  title: Text('Sem número'),
                                  value: controller.addressNoNumber,
                                  controlAffinity:
                                      ListTileControlAffinity.leading,
                                  onChanged: controller.canEdit
                                      ? (value) {
                                          controller
                                              .toggleAddressNoNumber(value!);
                                          setState(() {});
                                        }
                                      : null,
                                ),
                                )
                            ],
                          ),
                            second: TextFormField(
                            controller: controller.complementController,
                            style: TextStyles.input,
                            keyboardType: TextInputType.text,
                            textInputAction: TextInputAction.next,
                            enabled: controller.canEdit,
                            textCapitalization: TextCapitalization.characters,
                            decoration: InputDecoration(
                              labelText: 'Complemento',
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                            ),
                            validator: (value) =>
                                controller.complementValidator(value),
                          ),
                          ),
                          DesktopFieldPair(
                            first: TextFormField(
                            controller: controller.neighbornhoodController,
                            style: TextStyles.input,
                            keyboardType: TextInputType.text,
                            textInputAction: TextInputAction.next,
                            enabled: controller.canEdit,
                            textCapitalization: TextCapitalization.characters,
                            decoration: InputDecoration(
                              labelText: 'Bairro',
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                            ),
                            validator: (value) =>
                                controller.neighborhoodValidator(value),
                          ),
                            second: GestureDetector(
                            onTap: controller.canEdit
                                ? () async {
                                    await controller.searchEstate(context);
                                    setState(() {});
                                  }
                                : null,
                            child: TextFormField(
                              controller: controller.estateController,
                              enabled: false,
                              style: TextStyles.input,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: 'Estado',
                                floatingLabelBehavior:
                                    FloatingLabelBehavior.always,
                                errorStyle: TextStyle(
                                    color: Theme.of(context).colorScheme.error),
                              ),
                              validator: (_) =>
                                  controller.estateValidator(controller.estate),
                            ),
                          ),
                          ),
                          DesktopFieldPair(
                            first: GestureDetector(
                            onTap: controller.canEdit
                                ? () async {
                                    await controller.searchCity(context);
                                    setState(() {});
                                  }
                                : null,
                            child: TextFormField(
                              controller: controller.cityController,
                              enabled: false,
                              style: TextStyles.input,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: 'Cidade',
                                floatingLabelBehavior:
                                    FloatingLabelBehavior.always,
                                errorStyle: TextStyle(
                                    color: Theme.of(context).colorScheme.error),
                              ),
                              validator: (_) =>
                                  controller.cityValidator(controller.city),
                            ),
                          ),
                            second: GestureDetector(
                            onTap: controller.canEdit
                                ? () async {
                                    await controller.searchGroup(context);
                                    setState(() {});
                                  }
                                : null,
                            child: TextFormField(
                              controller: controller.groupController,
                              enabled: false,
                              style: TextStyles.input,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: 'Grupo',
                                floatingLabelBehavior:
                                    FloatingLabelBehavior.always,
                              ),
                            ),
                          ),
                          ),
                          DesktopFieldPair(
                            first: GestureDetector(
                            onTap: controller.canEdit
                                ? () async {
                                    await controller.searchRegion(context);
                                    setState(() {});
                                  }
                                : null,
                            child: TextFormField(
                              controller: controller.regionController,
                              enabled: false,
                              style: TextStyles.input,
                              decoration: InputDecoration(
                                labelText: 'Região',
                                floatingLabelBehavior:
                                    FloatingLabelBehavior.always,
                              ),
                            ),
                          ),
                            second: const SizedBox.shrink(),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: DesktopMetrics.floatingLabelGap,
                            ),
                            child: TextFormField(
                              controller: controller.noteController,
                              style: TextStyles.input,
                              keyboardType: TextInputType.multiline,
                              textInputAction: TextInputAction.done,
                              minLines: 1,
                              maxLines: 10,
                              enabled: controller.canEdit,
                              textCapitalization: TextCapitalization.characters,
                              decoration: InputDecoration(
                                labelText: 'Observação',
                                floatingLabelBehavior:
                                    FloatingLabelBehavior.always,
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
                                          if (!kIsWeb)
                                            File(controller.photoPath01!)
                                                .delete(),
                                          controller.photoPath01 = null,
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
                                          if (!kIsWeb)
                                            File(controller.photoPath02!)
                                                .delete(),
                                          controller.photoPath02 = null,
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
                return Container(
                  child: Center(
                    child: isIOS
                        ? CupertinoActivityIndicator(radius: 22)
                        : CircularProgressIndicator(),
                  ),
                );
              }
            }),
        bottomNavigationBar: Visibility(
          visible: customer == null,
          child: SafeArea(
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
                  onTapPrimary: () async => controller.cancel(context),
                  labelSecondary: "✅ Salvar",
                  onTapSecondary: () async => controller.save(context),
                ),
              ],
            ),
          ),
        ),
        floatingActionButton: Visibility(
          visible: customer == null,
          child: FloatingActionButton(
            child: Icon(Icons.add_a_photo_outlined),
            onPressed: () async {
              await controller.takePhoto(context);
              setState(() {});
            },
          ),
        ),
      ),
    );
  }
}
