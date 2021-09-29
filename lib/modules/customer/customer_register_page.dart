import 'dart:io';

import 'package:bis/modules/customer/customer_register_controller.dart';
import 'package:bis/shared/models/city.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/models/estate.dart';
import 'package:bis/shared/models/group.dart';
import 'package:bis/shared/models/region.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/widgets/dropdown_search/dropdown_search_widget.dart';
import 'package:bis/shared/widgets/set_buttons/set_label_buttons.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:easy_mask/easy_mask.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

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

  _CustomerRegisterPageState(this.customer);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Cadastro de Clientes'),
      ),
      body: FutureBuilder(
          future: controller.init(customer),
          builder: (_, snapshot) {
            if (snapshot.hasData) {
              return SingleChildScrollView(
                child: Form(
                  key: controller.formKey,
                  child: Container(
                    margin: EdgeInsets.all(18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: controller.socialNameController,
                          style: TextStyles.input,
                          keyboardType: TextInputType.text,
                          textInputAction: TextInputAction.next,
                          enabled: controller.canEdit,
                          decoration: InputDecoration(
                            labelText: 'Razão social',
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                          ),
                          validator: (value) =>
                              controller.socialNameValidator(value),
                        ),
                        TextFormField(
                          controller: controller.fantasyNameController,
                          style: TextStyles.input,
                          keyboardType: TextInputType.text,
                          textInputAction: TextInputAction.next,
                          enabled: controller.canEdit,
                          decoration: InputDecoration(
                            labelText: 'Nome fantasia',
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                          ),
                          validator: (value) =>
                              controller.fantasyNameValidator(value),
                        ),
                        TextFormField(
                          controller: controller.documentController,
                          style: TextStyles.input,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          enabled: controller.canEdit,
                          decoration: InputDecoration(
                            labelText: 'CNPJ / CPF',
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                          ),
                          inputFormatters: [
                            TextInputMask(
                                mask: ['999.999.999-99', '99.999.999/9999-99'])
                          ],
                          validator: (value) =>
                              controller.documentValidator(value),
                        ),
                        TextFormField(
                          controller: controller.estateRegistrationController,
                          style: TextStyles.input,
                          keyboardType: TextInputType.visiblePassword,
                          textInputAction: TextInputAction.next,
                          enabled: controller.canEdit,
                          decoration: InputDecoration(
                            labelText: 'Inscrição Estadual',
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                          ),
                        ),
                        TextFormField(
                          controller: controller.phoneNumberController,
                          style: TextStyles.input,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          enabled: controller.canEdit,
                          decoration: InputDecoration(
                            labelText: 'Telefone',
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                          ),
                          inputFormatters: [
                            TextInputMask(
                                mask: ['(99) 9999-9999', '(99) 9 9999-9999'])
                          ],
                          validator: (value) =>
                              controller.phoneNumberValidator(value),
                        ),
                        TextFormField(
                          controller: controller.emailAddressController,
                          style: TextStyles.input,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          enabled: controller.canEdit,
                          decoration: InputDecoration(
                            labelText: 'Email',
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                          ),
                        ),
                        TextFormField(
                          controller: controller.zipCodeController,
                          style: TextStyles.input,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          enabled: controller.canEdit,
                          decoration: InputDecoration(
                            labelText: 'CEP',
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                          ),
                          inputFormatters: [TextInputMask(mask: '99999-999')],
                          validator: (value) =>
                              controller.zipCodeValidator(value),
                        ),
                        TextFormField(
                          controller: controller.addressController,
                          style: TextStyles.input,
                          keyboardType: TextInputType.text,
                          textInputAction: TextInputAction.next,
                          enabled: controller.canEdit,
                          decoration: InputDecoration(
                            labelText: 'Logradouro',
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                          ),
                          validator: (value) =>
                              controller.addressValidator(value),
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: controller.addressNumberController,
                                style: TextStyles.input,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.next,
                                enabled: controller.canEdit &&
                                    !controller.addressNoNumber,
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
                        TextFormField(
                          controller: controller.complementController,
                          style: TextStyles.input,
                          keyboardType: TextInputType.text,
                          textInputAction: TextInputAction.next,
                          enabled: controller.canEdit,
                          decoration: InputDecoration(
                            labelText: 'Complemento',
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                          ),
                          validator: (value) =>
                              controller.complementValidator(value),
                        ),
                        TextFormField(
                          controller: controller.neighbornhoodController,
                          style: TextStyles.input,
                          keyboardType: TextInputType.text,
                          textInputAction: TextInputAction.next,
                          enabled: controller.canEdit,
                          decoration: InputDecoration(
                            labelText: 'Bairro',
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                          ),
                          validator: (value) =>
                              controller.neighborhoodValidator(value),
                        ),
                        DropdownSearchWidget(
                          label: 'Estado',
                          hint: 'Selecione',
                          items: controller.estates,
                          selectedItem: controller.estate,
                          mode: Mode.BOTTOM_SHEET,
                          enabled: controller.canEdit,
                          itemAsString: (Estate? e) => e?.name ?? '',
                          validator: (Estate? value) => null,
                          onChanged: (Estate? value) async {
                            await controller.estateSelected(value!);
                            setState(() {});
                          },
                        ),
                        DropdownSearchWidget(
                          label: 'Cidade',
                          hint: 'Selecione',
                          items: controller.cities,
                          selectedItem: controller.city,
                          mode: Mode.BOTTOM_SHEET,
                          enabled: controller.canEdit,
                          itemAsString: (City? e) => e?.name ?? '',
                          validator: (City? value) =>
                              controller.cityValidator(value),
                          onChanged: (City? value) => controller.city = value,
                        ),
                        DropdownSearchWidget(
                          label: 'Grupo',
                          hint: controller.canEdit
                              ? 'Selecione'
                              : 'Região não informada',
                          items: controller.groups,
                          selectedItem: controller.group,
                          mode: Mode.BOTTOM_SHEET,
                          enabled: controller.canEdit,
                          itemAsString: (Group? e) => e?.name ?? '',
                          onChanged: (Group? value) => controller.group = value,
                        ),
                        DropdownSearchWidget(
                          label: 'Região',
                          hint: controller.canEdit
                              ? 'Selecione'
                              : 'Região não informada',
                          items: controller.regions,
                          selectedItem: controller.region,
                          mode: Mode.BOTTOM_SHEET,
                          enabled: controller.canEdit,
                          itemAsString: (Region? e) => e?.name ?? '',
                          onChanged: (Region? value) =>
                              controller.region = value,
                        ),
                        TextFormField(
                          controller: controller.noteController,
                          style: TextStyles.input,
                          keyboardType: TextInputType.multiline,
                          textInputAction: TextInputAction.done,
                          minLines: 1,
                          maxLines: 10,
                          enabled: controller.canEdit,
                          decoration: InputDecoration(
                            labelText: 'Observação',
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                          ),
                        ),
                        // InputText.normalTitle(
                        //   controller: controller.socialNameController,
                        //   title: 'Razão social',
                        //   enabled: controller.canEdit,
                        //   validator: (value) =>
                        //       controller.socialNameValidator(value),
                        //   inputAction: TextInputAction.next,
                        // ),
                        // InputText.normalTitle(
                        //   controller: controller.fantasyNameController,
                        //   title: 'Nome fantasia',
                        //   enabled: controller.canEdit,
                        //   validator: (value) =>
                        //       controller.fantasyNameValidator(value),
                        //   inputAction: TextInputAction.next,
                        // ),
                        // InputText.no+
                        // InputText.normalTitle(
                        //   controller: controller.zipCodeController,
                        //   title: 'CEP',
                        //   enabled: controller.canEdit,
                        //   inputAction: TextInputAction.next,
                        //   // inputFormatters: [TextInputMask(mask: '99999-999')],
                        //   validator: (value) =>
                        //       controller.zipCodeValidator(value),
                        // ),
                        // InputText.normalTitle(
                        //   controller: controller.addressController,
                        //   title: 'Logradouro',
                        //   enabled: controller.canEdit,
                        //   inputAction: TextInputAction.next,
                        //   validator: (value) =>
                        //       controller.addressNumberValidator(value),
                        // ),
                        // Row(
                        //   children: [
                        //     Expanded(
                        //       child: InputText.normalTitle(
                        //         controller: controller.addressNumberController,
                        //         title: 'Número',
                        //         enabled: controller.canEdit &&
                        //             !controller.addressNoNumber,
                        //         inputAction: TextInputAction.next,
                        //         validator: (value) =>
                        //             controller.addressNumberValidator(value),
                        //       ),
                        //     ),
                        //     Expanded(
                        //       child: CheckboxListTile(
                        //         title: Text('Sem número'),
                        //         value: controller.addressNoNumber,
                        //         controlAffinity:
                        //             ListTileControlAffinity.leading,
                        //         onChanged: controller.canEdit
                        //             ? (value) {
                        //                 controller
                        //                     .toggleAddressNoNumber(value!);
                        //                 setState(() {});
                        //               }
                        //             : null,
                        //       ),
                        //     )
                        //   ],
                        // ),
                        // InputText.normalTitle(
                        //   controller: controller.complementController,
                        //   title: 'Complemento',
                        //   enabled: controller.canEdit,
                        //   inputAction: TextInputAction.next,
                        //   validator: (value) =>
                        //       controller.complementValidator(value),
                        // ),
                        // InputText.normalTitle(
                        //   controller: controller.neighbornhoodController,
                        //   title: 'Bairro',
                        //   enabled: controller.canEdit,
                        //   inputAction: TextInputAction.next,
                        //   validator: (value) =>
                        //       controller.neighborhoodValidator(value),
                        // ),
                        // DropdownSearchWidget(
                        //   items: controller.estates,
                        //   selectedItem: controller.estate,
                        //   title: 'Estado',
                        //   popupTitle: 'Estado',
                        //   hint: 'Selecione um estado',
                        //   enabled: controller.canEdit,
                        //   itemAsString: (Estate? e) => e?.name ?? '',
                        //   validator: (Estate? value) =>
                        //       controller.estateValidator(value),
                        //   onChanged: (Estate? value) async {
                        //     await controller.estateSelected(value!);
                        //     setState(() {});
                        //   },
                        // ),
                        // DropdownSearchWidget(
                        //   items: controller.cities,
                        //   selectedItem: controller.city,
                        //   title: 'Município',
                        //   popupTitle: 'Município',
                        //   hint: 'Selecione um município',
                        //   enabled: controller.canEdit,
                        //   itemAsString: (City? e) => e?.name ?? '',
                        //   validator: (City? value) =>
                        //       controller.cityValidator(value),
                        //   onChanged: (City? value) => controller.city = value,
                        // ),
                        // DropdownSearchWidget(
                        //   items: controller.groups,
                        //   selectedItem: controller.group,
                        //   title: 'Grupo',
                        //   popupTitle: 'Grupo',
                        //   hint: controller.canEdit
                        //       ? 'Selecione um grupo'
                        //       : 'Grupo não informado',
                        //   enabled: controller.canEdit,
                        //   itemAsString: (Group? e) => e?.name ?? '',
                        //   onChanged: (Group? value) => controller.group = value,
                        // ),
                        // DropdownSearchWidget(
                        //   items: controller.regions,
                        //   selectedItem: controller.region,
                        //   title: 'Região',
                        //   popupTitle: 'Região',
                        //   hint: controller.canEdit
                        //       ? 'Selecione uma região'
                        //       : 'Região não informada',
                        //   enabled: controller.canEdit,
                        //   itemAsString: (Region? e) => e?.name ?? '',
                        //   onChanged: (Region? value) =>
                        //       controller.region = value,
                        // ),
                        // InputText.normalTitle(
                        //   controller: controller.noteController,
                        //   title: 'Observação',
                        //   enabled: controller.canEdit,
                        //   inputAction: TextInputAction.done,
                        // ),
                      ],
                    ),
                  ),
                ),
              );
            } else {
              return Container(
                child: Center(
                  child: Platform.isIOS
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
                labelPrimary: "Cancelar",
                onTapPrimary: () => Navigator.pop(context),
                labelSecondary: "Salvar",
                onTapSecondary: () async => controller.save(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
