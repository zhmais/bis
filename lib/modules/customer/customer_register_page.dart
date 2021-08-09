import 'package:bis/modules/customer/customer_register_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/widgets/input_text/input_text.dart';
import 'package:bis/shared/widgets/set_buttons/set_label_buttons.dart';
import 'package:flutter/material.dart';

class CustomerRegisterPage extends StatefulWidget {
  const CustomerRegisterPage({Key? key}) : super(key: key);

  @override
  _CustomerRegisterPageState createState() => _CustomerRegisterPageState();
}

class _CustomerRegisterPageState extends State<CustomerRegisterPage> {
  final controller = CustomerRegisterController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Cadastro de Clientes'),
      ),
      body: SingleChildScrollView(
        child: Form(
          key: controller.formKey,
          child: Container(
            margin: EdgeInsets.all(18),
            child: Column(
              children: [
                InputText.normalTitle(
                  controller: controller.socialNameController,
                  title: 'Razão social',
                  validator: (value) => controller.socialNameValidator(value),
                  inputAction: TextInputAction.next,
                ),
                InputText.normalTitle(
                  controller: controller.fantasyNameController,
                  title: 'Nome fantasia',
                  validator: (value) => controller.fantasyNameValidator(value),
                  inputAction: TextInputAction.next,
                ),
                InputText.normalTitle(
                  controller: controller.documentController,
                  title: 'CNPJ / CPF',
                  validator: (value) => controller.documentValidator(value),
                  inputAction: TextInputAction.next,
                ),
                InputText.normalTitle(
                  title: 'Logradouro',
                  inputAction: TextInputAction.next,
                ),
                InputText.normalTitle(
                  title: 'Número',
                  inputAction: TextInputAction.next,
                ),
                InputText.normalTitle(
                  title: 'Complemento',
                  inputAction: TextInputAction.next,
                ),
                InputText.normalTitle(
                  title: 'Bairro',
                  inputAction: TextInputAction.next,
                ),
                InputText.normalTitle(
                  title: 'Município',
                  inputAction: TextInputAction.next,
                ),
                InputText.normalTitle(
                  title: 'Grupo',
                  inputAction: TextInputAction.next,
                ),
                InputText.normalTitle(
                  title: 'Região',
                  inputAction: TextInputAction.next,
                ),
                InputText.normalTitle(
                  title: 'Observação',
                  inputAction: TextInputAction.done,
                ),
              ],
            ),
          ),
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
              labelSecondary: "Salvar",
              onTapSecondary: () async => controller.save(),
            ),
          ],
        ),
      ),
    );
  }
}
