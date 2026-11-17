import 'package:bis/extensions/numeric_text_editing_controller.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:currency_text_input_formatter/currency_text_input_formatter.dart';
import 'package:flutter/material.dart';

class NumericTextFormField extends StatelessWidget {
  final NumericTextEditingController controller;
  final String labelText;
  final int decimals;
  final bool enabled;
  final String? prefixText;
  final TextAlign? textAlign;
  final bool? isDense;
  final FocusNode focusNode;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onFieldSubmitted;
  const NumericTextFormField({Key? key, required this.controller, required this.labelText, required this.decimals, this.enabled = true, this.prefixText, this.textAlign, this.isDense, required this.focusNode, this.validator, this.onFieldSubmitted}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      style: TextStyles.input,
      textAlign: textAlign ?? TextAlign.end,
      keyboardType: TextInputType.number,
      focusNode: focusNode,
      inputFormatters: [
        CurrencyTextInputFormatter.currency(
          locale: 'pt_BR',
          name: '',
          decimalDigits: decimals,
        )
      ],
      decoration: InputDecoration(
        labelText: labelText,
        isDense: isDense ?? false,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        border: OutlineInputBorder(),
        filled: !enabled,
        prefixText: prefixText,
      ),
      validator: validator,
      onFieldSubmitted: onFieldSubmitted,
      onChanged: (value) {
        if (value.isEmpty) controller.text = '0';
      },
      onTap: () {
        // Seleciona tudo ao tocar para facilitar sobrescrever o valor.
        // Post-frame evita que o caret padrão do Flutter sobrescreva a seleção.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          controller.selection = TextSelection(
            baseOffset: 0,
            extentOffset: controller.text.length,
          );
        });
      },
    );
  }
}
